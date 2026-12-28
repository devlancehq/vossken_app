import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:vossken_keystore/vossken_keystore.dart';

import '../../../domain/errors.dart';
import '../../../domain/models/sync/sync_device.dart';
import '../../../domain/models/sync/sync_phase.dart';
import '../../../domain/models/sync/sync_result.dart';
import '../../../domain/models/sync/sync_server.dart';
import '../../../domain/models/sync/sync_status.dart';
import '../../../domain/models/vault/vault_state.dart';
import '../../../utils/bytes.dart';
import '../../../utils/result.dart';
import '../../services/core_json.dart' as json;
import '../../services/vault_path_service.dart';
import '../../services/vault_session.dart';
import 'sync_mapper.dart';
import 'sync_repository.dart';

class SyncRepositoryLocal extends SyncRepository {
  SyncRepositoryLocal({
    required this._session,
    required this._keystore,
    required this._vaultPathService,
    String? platform,
    this._now = DateTime.now,
  }) : _platform = platform ?? Platform.operatingSystem,
       _wasUnlocked = _session.isUnlocked {
    _session.addListener(_onSession);
    _changes = _session.changes.listen((_) => _onChange());
    if (_wasUnlocked) unawaited(_afterUnlock());
  }

  static const tokenAccount = 'sync-refresh-token';
  static const changeDelay = Duration(seconds: 2);
  static const interval = Duration(minutes: 5);

  static const _storeFailed = AppException(AppError.syncLoginStoreFailed);
  static const _locked = VosskenException(
    VosskenError.locked,
    'The vault is locked',
  );

  final VaultSession _session;
  final VosskenKeystore _keystore;
  final VaultPathService _vaultPathService;
  final String _platform;
  final DateTime Function() _now;
  late final StreamSubscription<void> _changes;

  SyncPhase _phase = SyncPhase.unknown;
  SyncStatus _status = SyncStatus.off;
  DateTime? _lastSyncedAt;
  Exception? _problem;
  SyncResult? _lastResult;

  bool _wasUnlocked;
  bool _foreground = true;
  bool _disposed = false;
  DateTime? _lastAttempt;
  Timer? _changeTimer;
  Timer? _intervalTimer;

  /// Ends when every call that uses the login has ended.
  Future<void> _turns = Future.value();

  /// A run that waits for its turn.
  Future<Result<SyncResult>>? _waitingRun;

  /// The next event on the session's changes comes from a sync run.
  bool _ownChange = false;

  /// Goes up when the stored login is dropped, so that a call still running
  /// can't store its token afterwards.
  int _login = 0;

  @override
  SyncPhase get phase => _phase;

  @override
  SyncStatus get status => _status;

  @override
  DateTime? get lastSyncedAt => _lastSyncedAt;

  @override
  Exception? get problem => _problem;

  @override
  SyncResult? get lastResult => _lastResult;

  bool get _canSyncAlone =>
      !_disposed &&
      _session.isUnlocked &&
      _status.on &&
      (_phase == SyncPhase.idle || _phase == SyncPhase.syncing);

  // When runs start

  void _onSession() {
    final unlocked = _session.isUnlocked;
    if (_session.state == VaultState.none) {
      _status = SyncStatus.off;
      _lastSyncedAt = null;
      _lastResult = null;
      _update(SyncPhase.unknown);
    }
    if (unlocked == _wasUnlocked) return;
    _wasUnlocked = unlocked;
    if (unlocked) {
      unawaited(_afterUnlock());
      return;
    }
    _stopTimers();
    // The other phases wait for the user and still count after an unlock.
    if (_phase == SyncPhase.idle || _phase == SyncPhase.syncing) {
      _update(SyncPhase.unknown, _problem);
    }
  }

  Future<void> _afterUnlock() async {
    await refreshStatus();
    _syncSoon();
    _startInterval();
  }

  void _onChange() {
    if (_ownChange) {
      _ownChange = false;
      return;
    }
    _scheduleAfterChange();
  }

  void _scheduleAfterChange() {
    if (!_canSyncAlone) return;
    _changeTimer?.cancel();
    _changeTimer = Timer(changeDelay, _syncSoon);
  }

  void _startInterval() {
    _intervalTimer?.cancel();
    _intervalTimer = null;
    if (_disposed || !_foreground || !_session.isUnlocked) return;
    _intervalTimer = Timer.periodic(interval, (_) => _syncSoon());
  }

  void _stopTimers() {
    _changeTimer?.cancel();
    _changeTimer = null;
    _intervalTimer?.cancel();
    _intervalTimer = null;
  }

  @override
  void setForeground(bool foreground) {
    if (foreground == _foreground) return;
    _foreground = foreground;
    if (!foreground) {
      _stopTimers();
      return;
    }
    final last = _lastAttempt;
    if (last == null || _now().difference(last).abs() >= interval) {
      _syncSoon();
    }
    _startInterval();
  }

  void _syncSoon() {
    if (_canSyncAlone) unawaited(syncNow());
  }

  // Runs

  @override
  Future<Result<SyncStatus>> refreshStatus() async {
    final result = await _session.run(
      (core, vault) async => syncStatusFromCore(await core.syncStatus(vault)),
    );
    if (result case Ok(value: final status)) {
      _status = status;
      if (!_session.isUnlocked) {
        _notify();
      } else if (!status.on) {
        _update(SyncPhase.off);
      } else if (status.signedOut) {
        _update(SyncPhase.signedOut);
      } else if (_phase
          case SyncPhase.unknown || SyncPhase.off || SyncPhase.signedOut) {
        _update(SyncPhase.idle, _problem);
      } else {
        _notify();
      }
    }
    return result;
  }

  @override
  Future<Result<SyncResult>> syncNow() => _waitingRun ??= _inTurn(() {
    _waitingRun = null;
    return _run();
  });

  Future<Result<SyncResult>> _run() async {
    if (_disposed || !_session.isUnlocked) return const Result.error(_locked);
    _changeTimer?.cancel();
    _changeTimer = null;
    _lastAttempt = _now();
    final before = _phase == SyncPhase.unknown || _phase == SyncPhase.syncing
        ? SyncPhase.idle
        : _phase;
    final login = _login;
    var synced = false;
    _update(SyncPhase.syncing, _problem);

    // Not runUnlocked: the new token has to be stored even if the vault was
    // locked meanwhile.
    final result = await _withToken(
      (token) {
        return _session.run((core, vault) async {
          final data = await core.syncNow(vault, token);
          return (syncResultFromCore(data), json.str(data, 'refreshToken'));
        });
      },
      onSuccess: (value) {
        _announce(value);
        if (login != _login) return;
        synced = true;
        _lastResult = value;
        _lastSyncedAt = _now();
      },
    );

    if (login != _login) return result;
    switch (result) {
      case Ok():
        _afterRun(SyncPhase.idle);
        await refreshStatus();
      case Error(:final error):
        _onRunFailed(error, synced ? SyncPhase.idle : before);
    }
    return result;
  }

  /// Open lists reload, but the change must not start another run.
  void _announce(SyncResult result) {
    if (!result.changedHere || _disposed) return;
    _ownChange = true;
    _session.notifyChanged();
  }

  void _onRunFailed(Exception error, SyncPhase before) {
    switch (error) {
      case VosskenException(error: VosskenError.signedOut):
        break;
      case VosskenException(error: VosskenError.loginNeeded):
        _status = _status.copyWith(loginNeeded: true);
        _update(SyncPhase.loginNeeded);
      case VosskenException(error: VosskenError.serverIdentityChanged):
        _update(SyncPhase.identityChanged);
      case VosskenException(error: VosskenError.tampered):
        _update(SyncPhase.stopped, error);
      case VosskenException(error: VosskenError.syncOff):
        _status = SyncStatus.off;
        _update(SyncPhase.off);
      case VosskenException(
        error: VosskenError.locked || VosskenError.invalidHandle,
      ):
        _afterRun(before);
      default:
        _afterRun(before, error);
    }
  }

  /// Like [_update], but a vault that was locked meanwhile has no idle phase.
  void _afterRun(SyncPhase phase, [Exception? problem]) => _update(
    phase == SyncPhase.idle && !_session.isUnlocked
        ? SyncPhase.unknown
        : phase,
    problem,
  );

  // Turning sync on and off

  @override
  Future<Result<SyncServer>> checkServer(String url, String pin) =>
      _session.runWithoutVault(
        (core) async =>
            syncServerFromCore(await core.syncCheckServer(url, pin)),
      );

  @override
  Future<Result<void>> enable(
    SyncServer server,
    Uint8List invite, {
    String deviceName = '',
  }) => _consuming([invite], () async {
    if (!_session.isUnlocked) return const Result.error(_locked);
    final login = _login;
    final enabled = await _session.run((core, vault) async {
      final data = await core.syncEnable(
        vault,
        server.origin,
        server.pin,
        invite,
      );
      return json.str(data, 'refreshToken');
    });
    switch (enabled) {
      case Error(:final error):
        return Result.error(error);
      case Ok(value: final token):
        final saved = await _saveToken(token, login);
        // Other devices show an unnamed device if this fails.
        await _rename(deviceName);
        await refreshStatus();
        _syncSoon();
        return saved;
    }
  });

  @override
  Future<Result<void>> join(
    SyncServer server,
    String vaultId,
    Uint8List password,
    Uint8List secretKey, {
    String deviceName = '',
  }) => _consuming([password, secretKey], () async {
    if (_session.state case VaultState.locked || VaultState.unlocked) {
      return const Result.error(
        VosskenException(VosskenError.conflict, 'There is already a vault'),
      );
    }
    final String path;
    switch (await _vaultPathService.vaultFilePath()) {
      case Ok(:final value):
        path = value;
      case Error(:final error):
        return Result.error(error);
    }
    final login = _login;
    final joined = await _session.runWithoutVault((core) async {
      final joined = await core.syncJoin(
        path,
        server.origin,
        server.pin,
        vaultId.trim(),
        password,
        secretKey,
      );
      // This also schedules the first run, which waits for this turn to end.
      await _session.attach(joined.handle, unlocked: true);
      return joined.refreshToken;
    });
    switch (joined) {
      case Error(:final error):
        return Result.error(error);
      case Ok(value: final token):
        final saved = await _saveToken(token, login);
        await _rename(deviceName);
        await refreshStatus();
        return saved;
    }
  });

  @override
  Future<Result<void>> disable({required bool deleteFromServer}) =>
      _inTurn(() async {
        final disabled = await _session.run(
          (core, vault) =>
              core.syncDisable(vault, deleteFromServer: deleteFromServer),
        );
        return disabled is Error<void> ? disabled : await forget();
      });

  @override
  Future<Result<void>> forget() {
    _changeTimer?.cancel();
    _changeTimer = null;
    _status = SyncStatus.off;
    _lastSyncedAt = null;
    _lastResult = null;
    _update(SyncPhase.off);
    _login++;
    return _dropToken();
  }

  @override
  Future<Result<void>> setPin(String pin) => _inTurn(() async {
    final result = await _session.run(
      (core, vault) => core.syncSetPin(vault, pin),
    );
    if (result is Ok<void>) await _resume();
    return result;
  });

  @override
  Future<Result<List<String>>> relogin(
    Uint8List password, {
    Uint8List? secretKey,
  }) {
    final key = secretKey ?? Uint8List(0);
    return _consuming([password, key], () async {
      final login = _login;
      final wasLocked = !_session.isUnlocked;
      final lockCount = _session.lockCount;
      final result = await _session.run((core, vault) async {
        final data = await core.syncRelogin(vault, password, key);
        return (json.strings(data['damaged']), json.str(data, 'refreshToken'));
      });
      switch (result) {
        case Error(:final error):
          // The core may have unlocked the vault before it failed.
          if (wasLocked) await _session.lock();
          if (_isSignedOut(error)) await _onSignedOut();
          return Result.error(error);
        case Ok(value: (final damaged, final token)):
          final saved = await _saveToken(token, login);
          if (wasLocked) {
            _session.markUnlocked(since: lockCount);
            // A lock won meanwhile, so the core must not stay unlocked.
            if (!_session.isUnlocked) await _session.lock();
          }
          await _resume();
          return switch (saved) {
            Ok() => Result.ok(damaged),
            Error(:final error) => Result.error(error),
          };
      }
    });
  }

  @override
  Future<Result<void>> rejoin(Uint8List password) =>
      _consuming([password], () async {
        if (!_session.isUnlocked) return const Result.error(_locked);
        final result = await _session.run(
          (core, vault) => core.syncRejoin(vault, password),
        );
        if (result is Error<void>) return result;
        // The login belonged to the device ID this one had before.
        final dropped = await _dropToken();
        await _resume();
        return dropped;
      });

  /// The user solved what the last phase was waiting for.
  Future<void> _resume() async {
    _afterRun(SyncPhase.idle);
    await refreshStatus();
    _syncSoon();
  }

  // Devices

  @override
  Future<Result<List<SyncDevice>>> devices() async {
    // The server only knows IDs. Names, and who was removed or joined again,
    // come with the vault.
    if (await syncNow()
        case Error(
          error: final VosskenException error,
        )
        when error.error == VosskenError.network) {
      return Result.error(error);
    }
    return _inTurn(
      () => _withToken(
        (token) => _session.run((core, vault) async {
          final data = await core.syncDevices(vault, token);
          return (syncDevicesFromCore(data), json.str(data, 'refreshToken'));
        }),
      ),
    );
  }

  @override
  Future<Result<void>> revokeDevice(String deviceId) => _inTurn(
    () => _withToken<void>(
      (token) => _session.run((core, vault) async {
        final data = await core.syncRevokeDevice(vault, deviceId, token);
        return (null, json.str(data, 'refreshToken'));
      }),
    ),
  );

  @override
  Future<Result<void>> removeDevice(String deviceId) async {
    final result = await _session.runUnlocked(
      (core, vault) => core.syncRemoveDevice(vault, deviceId, _platform),
    );
    if (result is Ok<void>) _scheduleAfterChange();
    return result;
  }

  @override
  Future<Result<void>> signOutThisDevice() => _inTurn(
    () => _session.runUnlocked((core, vault) => core.syncSignOut(vault)),
  );

  @override
  Future<Result<String>> defaultDeviceName() async =>
      switch (await _vaultPathService.deviceModel()) {
        Ok(:final value) => Result.ok(
          String.fromCharCodes(value.runes.take(maxDeviceNameLength)).trim(),
        ),
        Error(:final error) => Result.error(error),
      };

  @override
  Future<Result<void>> renameDevice(String name) async {
    final result = await _rename(name);
    if (result is Ok<void>) _scheduleAfterChange();
    return result;
  }

  Future<Result<void>> _rename(String name) => _session.runUnlocked(
    (core, vault) => core.syncRenameDevice(vault, name.trim(), _platform),
  );

  @override
  Future<Result<void>> acknowledgeDevices() async {
    final result = await _session.run(
      (core, vault) => core.syncAckDevices(vault),
    );
    if (result is Ok<void>) await refreshStatus();
    return result;
  }

  // The login

  /// Runs [body] after every earlier call that uses the login.
  Future<T> _inTurn<T>(Future<T> Function() body) {
    final turn = _turns.then((_) => body());
    _turns = turn.then<void>((_) {}, onError: (_) {});
    return turn;
  }

  /// Like [_inTurn], and zeroes [secrets] whatever happens.
  Future<T> _consuming<T>(
    List<Uint8List> secrets,
    Future<T> Function() body,
  ) => _inTurn(() async {
    try {
      return await body();
    } finally {
      secrets.forEach(wipe);
    }
  });

  /// Gives [call] the stored token and stores the one it returns: the server
  /// replaces a token each time it is used.
  Future<Result<T>> _withToken<T>(
    Future<Result<(T, String)>> Function(Uint8List token) call, {
    void Function(T value)? onSuccess,
  }) async {
    if (!_session.isUnlocked) return const Result.error(_locked);
    final login = _login;
    final Uint8List token;
    try {
      token = await _keystore.read(tokenAccount) ?? Uint8List(0);
    } on Exception catch (e) {
      // Nothing can read it any more, so the next call has to log in again.
      if (e case KeystoreException(
        code: KeystoreErrorCode.corrupted || KeystoreErrorCode.keyUnusable,
      )) {
        await _dropToken();
      }
      return const Result.error(_storeFailed);
    }
    try {
      switch (await call(token)) {
        case Error(:final error):
          if (_isSignedOut(error)) await _onSignedOut();
          return Result.error(error);
        case Ok(value: (final value, final newToken)):
          onSuccess?.call(value);
          return switch (await _saveToken(newToken, login)) {
            Ok() => Result.ok(value),
            Error(:final error) => Result.error(error),
          };
      }
    } finally {
      wipe(token);
    }
  }

  /// An empty [token] means that there is no login to keep.
  Future<Result<void>> _saveToken(String token, int login) async {
    if (login != _login) return const Result.ok(null);
    if (token.isEmpty) return _dropToken();
    try {
      await _keystore.save(tokenAccount, utf8.encode(token));
      return const Result.ok(null);
    } on Exception {
      // The one still stored was just used up.
      await _dropToken();
      return const Result.error(_storeFailed);
    }
  }

  Future<Result<void>> _dropToken() async {
    try {
      await _keystore.delete(tokenAccount);
      return const Result.ok(null);
    } on Exception {
      return const Result.error(_storeFailed);
    }
  }

  static bool _isSignedOut(Exception error) =>
      error is VosskenException && error.error == VosskenError.signedOut;

  Future<void> _onSignedOut() async {
    _changeTimer?.cancel();
    _changeTimer = null;
    _status = _status.copyWith(signedOut: true, loginNeeded: false);
    _update(SyncPhase.signedOut);
    await _dropToken();
  }

  void _update(SyncPhase phase, [Exception? problem]) {
    _phase = phase;
    _problem = problem;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _stopTimers();
    unawaited(_changes.cancel());
    _session.removeListener(_onSession);
    super.dispose();
  }
}
