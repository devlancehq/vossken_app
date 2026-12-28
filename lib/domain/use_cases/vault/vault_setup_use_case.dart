import 'dart:convert';
import 'dart:typed_data';

import '../../../data/repositories/backup/backup_repository.dart';
import '../../../data/repositories/secret_key/secret_key_repository.dart';
import '../../../data/repositories/session/session_repository.dart';
import '../../../data/repositories/sync/sync_repository.dart';
import '../../../utils/bytes.dart';
import '../../../utils/result.dart';
import '../../errors.dart';
import '../../models/backup/import_result.dart';
import '../../models/sync/sync_server.dart';
import 'leftover_keys_use_case.dart';

/// Makes this device's vault: a new one, from a backup or from a server.
///
/// A vault is only kept if its Secret Key could be stored. Otherwise it is
/// deleted again and the result is `AppError.secureStoreFailed`. A backup or
/// a server copy is never touched.
///
/// Every [Uint8List] passed in is zeroed when the call ends.
class VaultSetupUseCase {
  const VaultSetupUseCase({
    required this._sessionRepository,
    required this._secretKeyRepository,
    required this._backupRepository,
    required this._syncRepository,
    required this._leftoverKeysUseCase,
  });

  final SessionRepository _sessionRepository;
  final SecretKeyRepository _secretKeyRepository;
  final BackupRepository _backupRepository;
  final SyncRepository _syncRepository;
  final LeftoverKeysUseCase _leftoverKeysUseCase;

  /// Slow. Returns the Secret Key for the Emergency Kit. Drop it as soon as
  /// it is no longer shown.
  Future<Result<String>> create(Uint8List password, Uint8List confirm) async {
    if (!bytesEqual(password, confirm)) {
      wipe(password);
      wipe(confirm);
      return const Result.error(AppException(AppError.passwordsDontMatch));
    }
    wipe(confirm);
    return _setUp(
      password,
      make: () => _sessionRepository.create(password),
      secretKeyOf: utf8.encode,
    );
  }

  /// Slow. [backupPath] comes from [BackupRepository.pick].
  Future<Result<ImportResult>> restore(
    String backupPath,
    Uint8List password,
    Uint8List secretKey,
  ) => _withSecretKey(
    password,
    secretKey,
    () => _backupRepository.restore(backupPath, password, secretKey),
  );

  /// Slow.
  Future<Result<void>> join(
    SyncServer server,
    String vaultId,
    Uint8List password,
    Uint8List secretKey, {
    String deviceName = '',
  }) => _withSecretKey(password, secretKey, () async {
    final joined = await _syncRepository.join(
      server,
      vaultId,
      password,
      secretKey,
      deviceName: deviceName,
    );
    return switch (joined) {
      // The vault is there and can log in again with its own key.
      Error(error: AppException(error: AppError.syncLoginStoreFailed)) =>
        const Result.ok(null),
      _ => joined,
    };
  }, onUndo: _syncRepository.forget);

  Future<Result<T>> _withSecretKey<T>(
    Uint8List password,
    Uint8List secretKey,
    Future<Result<T>> Function() make, {
    Future<void> Function()? onUndo,
  }) async {
    final toStore = Uint8List.fromList(secretKey);
    try {
      return await _setUp(
        password,
        make: make,
        secretKeyOf: (_) => toStore,
        onUndo: onUndo,
      );
    } finally {
      wipe(secretKey);
      wipe(toStore);
    }
  }

  Future<Result<T>> _setUp<T>(
    Uint8List password, {
    required Future<Result<T>> Function() make,
    required Uint8List Function(T made) secretKeyOf,
    Future<void> Function()? onUndo,
  }) async {
    // [make] zeroes the password, and only the right one can delete a vault.
    final undoPassword = Uint8List.fromList(password);
    try {
      final cleared = await _leftoverKeysUseCase.clear();
      if (cleared case Error(:final error)) return Result.error(error);
      final made = await make();
      if (made case Ok(:final value)) {
        final stored = await _secretKeyRepository.save(secretKeyOf(value));
        if (stored is Error<void>) {
          await _undo(undoPassword);
          await onUndo?.call();
          return const Result.error(AppException(AppError.secureStoreFailed));
        }
      }
      return made;
    } finally {
      wipe(password);
      wipe(undoPassword);
    }
  }

  Future<void> _undo(Uint8List password) async {
    final deleted = await _sessionRepository.deleteVault(password);
    if (deleted is Error<void>) await _sessionRepository.lock();
  }
}
