import 'dart:typed_data';

import '../../../data/repositories/biometric/biometric_repository.dart';
import '../../../data/repositories/session/session_repository.dart';
import '../../../utils/bytes.dart';
import '../../../utils/result.dart';
import '../../errors.dart';

class PasswordChangeUseCase {
  const PasswordChangeUseCase({
    required this._sessionRepository,
    required this._biometricRepository,
  });

  final SessionRepository _sessionRepository;
  final BiometricRepository _biometricRepository;

  /// Slow. Every buffer is zeroed. Biometric unlock is turned off, because
  /// its key belongs to the old password.
  Future<Result<void>> change(
    Uint8List current,
    Uint8List next,
    Uint8List confirm,
  ) async {
    try {
      if (!bytesEqual(next, confirm)) {
        return const Result.error(AppException(AppError.passwordsDontMatch));
      }
      final changed = await _sessionRepository.changePassword(current, next);
      // If this fails, the vault refuses the old key anyway.
      if (changed is Ok<void>) await _biometricRepository.disable();
      return changed;
    } finally {
      wipe(current);
      wipe(next);
      wipe(confirm);
    }
  }
}
