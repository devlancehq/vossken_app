import 'dart:typed_data';

import '../../../data/repositories/biometric/biometric_repository.dart';
import '../../../data/repositories/sync/sync_repository.dart';
import '../../../utils/result.dart';
import '../../errors.dart';

class SyncReloginUseCase {
  const SyncReloginUseCase({
    required this._syncRepository,
    required this._biometricRepository,
  });

  final SyncRepository _syncRepository;
  final BiometricRepository _biometricRepository;

  /// Slow. Logs the unlocked vault in with the master password that was set
  /// on another device. [password] is zeroed. Biometric unlock is turned off,
  /// because its key belongs to the old password.
  Future<Result<void>> relogin(Uint8List password) async {
    final result = await _syncRepository.relogin(password);
    switch (result) {
      case Ok() ||
          Error(error: AppException(error: AppError.syncLoginStoreFailed)):
        await _biometricRepository.disable();
      case Error():
    }
    return result;
  }
}
