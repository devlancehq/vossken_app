import '../../../data/repositories/auto_lock/auto_lock_repository.dart';
import '../../../data/repositories/clipboard/clipboard_repository.dart';
import '../../../data/repositories/screen_protection/screen_protection_repository.dart';
import '../../../data/repositories/settings/settings_repository.dart';
import '../../../utils/result.dart';

/// Hands the settings to everything that keeps its own copy.
class SettingsApplyUseCase {
  const SettingsApplyUseCase({
    required this._settingsRepository,
    required this._autoLockRepository,
    required this._clipboardRepository,
    required this._screenProtectionRepository,
  });

  final SettingsRepository _settingsRepository;
  final AutoLockRepository _autoLockRepository;
  final ClipboardRepository _clipboardRepository;
  final ScreenProtectionRepository _screenProtectionRepository;

  /// Call after the settings were loaded or reset.
  Future<Result<void>> apply() {
    final settings = _settingsRepository.settings;
    _autoLockRepository.setTimeout(settings.autoLock.timeout);
    _clipboardRepository.setExpiry(settings.clipboardExpiry.duration);
    return _screenProtectionRepository.setAppWide(
      enabled: settings.blockScreenshots,
    );
  }
}
