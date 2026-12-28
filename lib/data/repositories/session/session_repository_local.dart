import 'dart:typed_data';

import 'package:vossken_core/vossken_core.dart';

import '../../../domain/models/vault/unlock_result.dart';
import '../../../domain/models/vault/vault_state.dart';
import '../../../utils/bytes.dart';
import '../../../utils/result.dart';
import '../../services/file_service.dart';
import '../../services/vault_path_service.dart';
import '../../services/vault_session.dart';
import 'session_mapper.dart';
import 'session_repository.dart';

class SessionRepositoryLocal extends SessionRepository {
  SessionRepositoryLocal({
    required this._session,
    required this._vaultPathService,
    required this._fileService,
  }) {
    _session.addListener(_onSessionChanged);
  }

  final VaultSession _session;
  final VaultPathService _vaultPathService;
  final FileService _fileService;

  /// Null when unknown.
  int? _changeMark;
  Future<Result<void>>? _opening;

  /// Files the database can leave next to the vault file.
  static const _sideFiles = ['-wal', '-shm', '-journal'];

  static const _locked = VosskenException(
    VosskenError.locked,
    'The vault is locked',
  );
  static const _alreadyUnlocked = VosskenException(
    VosskenError.invalidArgument,
    'The vault is already unlocked',
  );

  @override
  VaultState get state => _session.state;

  @override
  void dispose() {
    _session.removeListener(_onSessionChanged);
    super.dispose();
  }

  void _onSessionChanged() {
    if (!_session.isUnlocked) _changeMark = null;
    notifyListeners();
  }

  @override
  Future<Result<VaultState>> load() async {
    if (isUnlocked) return Result.ok(state);
    switch (await vaultExists()) {
      case Error(:final error):
        return Result.error(error);
      case Ok(value: false):
        return _stateAfter(await _session.close());
      case Ok(value: true):
        final opened = await _ensureOpen();
        if (opened is Error<void> && !isUnlocked) _session.markLocked();
        return _stateAfter(opened);
    }
  }

  Result<VaultState> _stateAfter(Result<void> result) => switch (result) {
    Ok() => Result.ok(state),
    Error(:final error) => Result.error(error),
  };

  @override
  Future<Result<bool>> vaultExists() async =>
      switch (await _vaultPathService.vaultFilePath()) {
        Ok(:final value) => await _fileService.exists(value),
        Error(:final error) => Result.error(error),
      };

  @override
  Future<Result<String>> create(Uint8List password) =>
      _consuming([password], () async {
        if (isUnlocked) return const Result.error(_alreadyUnlocked);
        final String path;
        switch (await _vaultPathService.vaultFilePath()) {
          case Ok(:final value):
            path = value;
          case Error(:final error):
            return Result.error(error);
        }
        final created = await _session.runWithoutVault(
          (core) => core.create(path, password),
        );
        switch (created) {
          case Error(:final error):
            return Result.error(error);
          case Ok(:final value):
            await _session.attach(value.handle, unlocked: true);
            await _takeChangeMark();
            return Result.ok(value.secretKey);
        }
      });

  @override
  Future<Result<UnlockResult>> unlock(
    Uint8List password,
    Uint8List secretKey,
  ) => _consuming(
    [password, secretKey],
    () => _unlock((core, vault) => core.unlock(vault, password, secretKey)),
  );

  @override
  Future<Result<UnlockResult>> unlockWithMasterKey(
    Uint8List masterKey,
    Uint8List secretKey,
  ) => _consuming(
    [masterKey, secretKey],
    () => _unlock(
      (core, vault) => core.unlockWithMasterKey(vault, masterKey, secretKey),
    ),
  );

  Future<Result<UnlockResult>> _unlock(
    Future<Json> Function(VosskenCore core, VaultHandle vault) call,
  ) async {
    if (isUnlocked) return const Result.error(_alreadyUnlocked);
    final lockCount = _session.lockCount;
    if (await _ensureOpen() case Error(:final error)) {
      return Result.error(error);
    }
    int? mark;
    var opened = false;
    final result = await _session.run((core, vault) async {
      final json = await call(core, vault);
      opened = true;
      final unlocked = unlockResultFromJson(json);
      // Taken before any list loads, so later writes stand out.
      mark = await _readChangeMark(core, vault);
      return unlocked;
    });
    if (result is Ok<UnlockResult>) {
      _session.markUnlocked(since: lockCount);
      if (isUnlocked) {
        _changeMark = mark;
        return result;
      }
    }
    if (!opened) return result;
    // The core may be unlocked while the session isn't.
    await _session.lock();
    return result is Error<UnlockResult>
        ? result
        : const Result.error(_locked);
  }

  @override
  Future<Result<void>> lock() => _session.lock();

  @override
  Future<Result<void>> verifyPassword(Uint8List password) => _consuming(
    [password],
    () => _session.runUnlocked(
      (core, vault) => core.verifyPassword(vault, password),
    ),
  );

  @override
  Future<Result<void>> changePassword(Uint8List current, Uint8List next) =>
      _consuming(
        [current, next],
        () => _session.runUnlocked((core, vault) async {
          await core.verifyPassword(vault, current);
          await core.changePassword(vault, next);
        }, writes: true),
      );

  @override
  Future<Result<Uint8List>> biometricKey(Uint8List password) => _consuming(
    [password],
    () => _session.runUnlocked(
      (core, vault) => core.biometricKey(vault, password),
    ),
  );

  @override
  Future<Result<String>> biometricBinding() =>
      _fromStatus(biometricBindingFromStatus);

  @override
  Future<Result<String>> vaultId() => _fromStatus(vaultIdFromStatus);

  Future<Result<T>> _fromStatus<T>(T Function(Json status) read) async {
    if (await _ensureOpen() case Error(:final error)) {
      return Result.error(error);
    }
    return _session.run(
      (core, vault) async => read(await core.status(vault)),
    );
  }

  @override
  Future<Result<List<String>>> damagedIds() => _session.runUnlocked(
    (core, vault) async =>
        unlockResultFromJson(await core.damaged(vault)).damagedIds,
  );

  @override
  Future<Result<bool>> checkOutsideChanges() async {
    if (!isUnlocked) return const Result.ok(false);
    switch (await _session.runUnlocked(_readChangeMark)) {
      case Error(:final error):
        return Result.error(error);
      case Ok(:final value):
        // An unknown mark counts as a change.
        final changed = value != _changeMark;
        _changeMark = value;
        if (changed) _session.notifyChanged();
        return Result.ok(changed);
    }
  }

  @override
  Future<Result<void>> deleteVault(
    Uint8List password, {
    Future<void> Function()? onVerified,
  }) async {
    final verified = await verifyPassword(password);
    if (verified is Error<void>) return verified;
    final String path;
    switch (await _vaultPathService.vaultFilePath()) {
      case Ok(:final value):
        path = value;
      case Error(:final error):
        return Result.error(error);
    }
    await onVerified?.call();
    final closed = await _session.close();
    if (closed is Error<void>) return closed;
    for (final file in [path, for (final s in _sideFiles) '$path$s']) {
      final deleted = await _fileService.deleteFile(file);
      if (deleted is Error<void>) {
        await load();
        return deleted;
      }
    }
    return const Result.ok(null);
  }

  /// Opens the vault file unless it is open already.
  Future<Result<void>> _ensureOpen() =>
      _opening ??= _open().whenComplete(() => _opening = null);

  Future<Result<void>> _open() async {
    final status = await _session.run((core, vault) => core.status(vault));
    switch (status) {
      case Ok():
        return const Result.ok(null);
      case Error(error: VosskenException(error: VosskenError.invalidHandle)):
        break;
      case Error(:final error):
        return Result.error(error);
    }
    final String path;
    switch (await _vaultPathService.vaultFilePath()) {
      case Ok(:final value):
        path = value;
      case Error(:final error):
        return Result.error(error);
    }
    final opened = await _session.runWithoutVault((core) => core.open(path));
    switch (opened) {
      case Error(:final error):
        return Result.error(error);
      case Ok(:final value):
        await _session.attach(value, unlocked: false);
        return const Result.ok(null);
    }
  }

  /// Without a mark, the next look only reloads once too often.
  Future<void> _takeChangeMark() async {
    final mark = await _session.runUnlocked(_readChangeMark);
    if (mark is Ok<int>) _changeMark = mark.value;
  }

  static Future<int> _readChangeMark(
    VosskenCore core,
    VaultHandle vault,
  ) async {
    final status = await core.status(vault);
    if (lockedFromStatus(status)) throw _locked;
    return changeMarkFromStatus(status);
  }

  /// Zeroes [secrets] when [body] ends, also when the core was never asked.
  static Future<Result<T>> _consuming<T>(
    List<Uint8List> secrets,
    Future<Result<T>> Function() body,
  ) async {
    try {
      return await body();
    } finally {
      secrets.forEach(wipe);
    }
  }
}
