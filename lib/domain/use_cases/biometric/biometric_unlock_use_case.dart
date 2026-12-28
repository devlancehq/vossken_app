import 'dart:typed_data';

import '../../../data/repositories/biometric/biometric_repository.dart';
import '../../../data/repositories/secret_key/secret_key_repository.dart';
import '../../../data/repositories/session/session_repository.dart';
import '../../../utils/bytes.dart';
import '../../../utils/result.dart';
import '../../errors.dart';
import '../../models/biometric/biometric_gate.dart';
import '../../models/biometric/biometric_prompt.dart';
import '../../models/vault/unlock_result.dart';

class BiometricUnlockUseCase {
  const BiometricUnlockUseCase({
    required this._sessionRepository,
    required this._secretKeyRepository,
    required this._biometricRepository,
  });

  final SessionRepository _sessionRepository;
  final SecretKeyRepository _secretKeyRepository;
  final BiometricRepository _biometricRepository;

  /// Shows the system prompt and unlocks. Fails with
  /// `AppError.biometricUnavailable` while the master password is needed, and
  /// with `AppError.biometricChanged` if the vault no longer accepts the key.
  Future<Result<UnlockResult>> unlock(BiometricPrompt prompt) async {
    if (await _biometricRepository.gate() is! BiometricReady) {
      return const Result.error(AppException(AppError.biometricUnavailable));
    }
    final String binding;
    switch (await _sessionRepository.biometricBinding()) {
      case Error(:final error):
        return Result.error(error);
      case Ok(:final value):
        binding = value;
    }
    final Uint8List secretKey;
    switch (await _secretKeyRepository.read()) {
      case Error(:final error):
        return Result.error(error);
      case Ok(value: null):
        return const Result.error(AppException(AppError.secretKeyMissing));
      case Ok(:final value?):
        secretKey = value;
    }
    try {
      switch (await _biometricRepository.unlock(binding, prompt)) {
        case Error(:final error):
          return Result.error(error);
        case Ok(value: final masterKey):
          final unlocked = await _sessionRepository.unlockWithMasterKey(
            masterKey,
            secretKey,
          );
          if (unlocked case Error(
            error: VosskenException(error: VosskenError.wrongPassword),
          )) {
            await _biometricRepository.invalidate();
            return const Result.error(AppException(AppError.biometricChanged));
          }
          return unlocked;
      }
    } finally {
      wipe(secretKey);
    }
  }
}
