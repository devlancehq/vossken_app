import 'package:flutter/foundation.dart';

import '../../../data/repositories/credentials/credentials_repository.dart';
import '../../../data/repositories/settings/settings_repository.dart';
import '../../../domain/models/credentials/provider_status.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// Whether the app fills in logins and passkeys on this device, which only the
/// system settings can change, and whether the system suggests accounts.
class PasskeysViewModel extends ChangeNotifier {
  PasskeysViewModel({
    required this._credentialsRepository,
    required this._settingsRepository,
  }) {
    openSystemSettings = Command0(_credentialsRepository.openSystemSettings);
    setSuggestAccounts = Command1(_setSuggestAccounts);
    _credentialsRepository.addListener(notifyListeners);
    _settingsRepository.addListener(notifyListeners);
  }

  final CredentialsRepository _credentialsRepository;
  final SettingsRepository _settingsRepository;

  late final Command0<void> openSystemSettings;
  late final Command1<void, bool> setSuggestAccounts;

  /// Only for iOS and macOS. Android asks the app itself each time.
  bool get suggestAccounts => _settingsRepository.settings.suggestAccounts;

  bool get isOn => _credentialsRepository.status.passkeysEnabled;

  ProviderState get state => _credentialsRepository.status.state;

  bool get arePasskeysSupported =>
      _credentialsRepository.status.passkeysSupported;

  bool get isSystemTooOld => _credentialsRepository.status.isSystemTooOld;

  /// The system's version if it is too old for logins or passkeys.
  String? get outdatedSystem => _credentialsRepository.status.outdatedSystem;

  bool get arePasswordsOn => _credentialsRepository.status.passwordsEnabled;

  /// Call when the page is visible again.
  Future<void> refresh() => _credentialsRepository.refresh();

  Future<Result<void>> _setSuggestAccounts(bool enabled) async {
    final result = await _credentialsRepository.setSuggestAccounts(
      enabled: enabled,
    );
    // The setting never says anything else than what the system has.
    if (result is Error<void>) return result;
    return _settingsRepository.setSuggestAccounts(enabled: enabled);
  }

  @override
  void dispose() {
    _credentialsRepository.removeListener(notifyListeners);
    _settingsRepository.removeListener(notifyListeners);
    setSuggestAccounts.dispose();
    openSystemSettings.dispose();
    super.dispose();
  }
}
