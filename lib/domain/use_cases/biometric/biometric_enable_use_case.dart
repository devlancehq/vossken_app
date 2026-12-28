import 'dart:typed_data';

import '../../../data/repositories/biometric/biometric_repository.dart';
import '../../../data/repositories/session/session_repository.dart';
import '../../../utils/bytes.dart';
import '../../../utils/result.dart';
import '../../models/biometric/biometric_prompt.dart';

class BiometricEnableUseCase {
  const BiometricEnableUseCase({
    required this._sessionRepository,
    required this._biometricRepository,
  });

  final SessionRepository _sessionRepository;
  final BiometricRepository _biometricRepository;

  /// Slow. Checks the master password first, then shows the system prompt.
  /// [password] is zeroed.
  Future<Result<void>> enable(
    Uint8List password,
    BiometricPrompt prompt,
  ) async {
    final String binding;
    switch (await _sessionRepository.biometricBinding()) {
      case Error(:final error):
        wipe(password);
        return Result.error(error);
      case Ok(:final value):
        binding = value;
    }
    return switch (await _sessionRepository.biometricKey(password)) {
      Ok(:final value) => await _biometricRepository.enable(
        value,
        binding,
        prompt,
      ),
      Error(:final error) => Result.error(error),
    };
  }
}
