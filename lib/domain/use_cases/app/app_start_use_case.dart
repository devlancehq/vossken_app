import '../../../data/repositories/backup/backup_repository.dart';
import '../../../data/repositories/biometric/biometric_repository.dart';
import '../../../data/repositories/emergency_kit/emergency_kit_repository.dart';
import '../../../data/repositories/key_file/key_file_repository.dart';
import '../../../data/repositories/screen_protection/screen_protection_repository.dart';
import '../../../data/repositories/session/session_repository.dart';
import '../../../data/repositories/settings/settings_repository.dart';
import '../../../utils/result.dart';
import '../../models/vault/vault_state.dart';
import '../vault/leftover_keys_use_case.dart';
import 'settings_apply_use_case.dart';

/// What has to happen once before the first screen.
class AppStartUseCase {
  const AppStartUseCase({
    required this._settingsRepository,
    required this._screenProtectionRepository,
    required this._settingsApplyUseCase,
    required this._backupRepository,
    required this._emergencyKitRepository,
    required this._keyFileRepository,
    required this._biometricRepository,
    required this._sessionRepository,
    required this._leftoverKeysUseCase,
  });

  final SettingsRepository _settingsRepository;
  final ScreenProtectionRepository _screenProtectionRepository;
  final SettingsApplyUseCase _settingsApplyUseCase;
  final BackupRepository _backupRepository;
  final EmergencyKitRepository _emergencyKitRepository;
  final KeyFileRepository _keyFileRepository;
  final BiometricRepository _biometricRepository;
  final SessionRepository _sessionRepository;
  final LeftoverKeysUseCase _leftoverKeysUseCase;

  /// Returns whether there is a vault. After an error, no vault may be made.
  Future<Result<VaultState>> start() async {
    await _settingsRepository.load();
    await _screenProtectionRepository.start();
    await _settingsApplyUseCase.apply();
    // A killed app can leave files with secrets behind.
    await _backupRepository.deleteTemporaryFiles();
    await _emergencyKitRepository.deleteLeftovers();
    await _keyFileRepository.deleteLeftovers();
    final cleared = await _leftoverKeysUseCase.clearOnFirstStart();
    if (cleared case Error(:final error)) return Result.error(error);
    await _biometricRepository.load();
    return _sessionRepository.load();
  }
}
