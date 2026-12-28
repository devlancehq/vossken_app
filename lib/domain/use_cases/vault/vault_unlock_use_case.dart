import 'dart:typed_data';

import '../../../data/repositories/biometric/biometric_repository.dart';
import '../../../data/repositories/secret_key/secret_key_repository.dart';
import '../../../data/repositories/session/session_repository.dart';
import '../../../data/repositories/sync/sync_repository.dart';
import '../../../utils/bytes.dart';
import '../../../utils/result.dart';
import '../../errors.dart';
import '../../models/vault/unlock_outcome.dart';
import '../../models/vault/unlock_result.dart';

/// Unlocks with the master password and the stored Secret Key, or a typed one
/// that is stored afterwards.
class VaultUnlockUseCase {
  const VaultUnlockUseCase({
    required this._sessionRepository,
    required this._secretKeyRepository,
    required this._biometricRepository,
    required this._syncRepository,
  });

  final SessionRepository _sessionRepository;
  final SecretKeyRepository _secretKeyRepository;
  final BiometricRepository _biometricRepository;
  final SyncRepository _syncRepository;

  /// Slow. Both secrets are zeroed.
  ///
  /// If the server refused this device's login, the master password may have
  /// changed on another device. Only then is a password that doesn't open
  /// this copy tried on the server.
  Future<Result<UnlockOutcome>> unlock(
    Uint8List password, {
    Uint8List? typedSecretKey,
  }) async {
    Uint8List? secretKey;
    try {
      secretKey = typedSecretKey;
      if (secretKey == null) {
        switch (await _secretKeyRepository.read()) {
          case Ok(value: null):
            return const Result.ok(
              UnlockOutcome.needsSecretKey(SecretKeyReason.missing),
            );
          case Ok(:final value?):
            secretKey = value;
          case Error(error: AppException(error: AppError.secretKeyUnusable)):
            return const Result.ok(
              UnlockOutcome.needsSecretKey(SecretKeyReason.unusable),
            );
          case Error(:final error):
            return Result.error(error);
        }
      }
      return await _unlock(
        password,
        secretKey,
        isTyped: typedSecretKey != null,
      );
    } finally {
      wipe(password);
      if (secretKey != null) wipe(secretKey);
    }
  }

  Future<Result<UnlockOutcome>> _unlock(
    Uint8List password,
    Uint8List secretKey, {
    required bool isTyped,
  }) async {
    var unlocked = await _sessionRepository.unlock(
      Uint8List.fromList(password),
      Uint8List.fromList(secretKey),
    );
    switch (unlocked) {
      // The core refused the stored key's format, so it is damaged.
      case Error(error: VosskenException(error: VosskenError.invalidArgument))
          when !isTyped && !_sessionRepository.isUnlocked:
        return const Result.ok(
          UnlockOutcome.needsSecretKey(SecretKeyReason.unusable),
        );
      case Error(error: VosskenException(error: VosskenError.wrongPassword))
          when await _isLoginNeeded():
        unlocked = await _logIn(password, secretKey);
      case _:
    }
    switch (unlocked) {
      case Error(:final error):
        return Result.error(error);
      case Ok(:final value):
        if (isTyped) {
          final stored = await _secretKeyRepository.save(
            Uint8List.fromList(secretKey),
          );
          if (stored case Error(:final error)) {
            await _sessionRepository.lock();
            return Result.error(error);
          }
        }
        await _biometricRepository.recordPasswordUnlock();
        return Result.ok(UnlockOutcome.unlocked(value));
    }
  }

  Future<bool> _isLoginNeeded() async =>
      switch (await _syncRepository.refreshStatus()) {
        Ok(:final value) => value.on && value.loginNeeded,
        Error() => false,
      };

  Future<Result<UnlockResult>> _logIn(
    Uint8List password,
    Uint8List secretKey,
  ) async {
    final result = await _syncRepository.relogin(
      Uint8List.fromList(password),
      secretKey: Uint8List.fromList(secretKey),
    );
    final List<String> damagedIds;
    switch (result) {
      case Ok(:final value):
        damagedIds = value;
      // The vault is unlocked. Only the login has to be repeated later.
      case Error(error: AppException(error: AppError.syncLoginStoreFailed))
          when _sessionRepository.isUnlocked:
        damagedIds = switch (await _sessionRepository.damagedIds()) {
          Ok(:final value) => value,
          Error() => const [],
        };
      case Error(:final error):
        return Result.error(error);
    }
    // The key kept behind biometrics belongs to the old password.
    await _biometricRepository.disable();
    if (!_sessionRepository.isUnlocked) {
      return const Result.error(
        VosskenException(VosskenError.locked, 'The vault is locked'),
      );
    }
    return Result.ok(UnlockResult(damagedIds: damagedIds));
  }
}
