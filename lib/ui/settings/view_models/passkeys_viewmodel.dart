import 'package:flutter/foundation.dart';

import '../../../data/repositories/credentials/credentials_repository.dart';
import '../../../domain/models/credentials/provider_status.dart';
import '../../../utils/command.dart';

/// Whether the app fills in logins and passkeys on this device. Only
/// the system settings can change it.
class PasskeysViewModel extends ChangeNotifier {
  PasskeysViewModel({required this._credentialsRepository}) {
    openSystemSettings = Command0(_credentialsRepository.openSystemSettings);
    _credentialsRepository.addListener(notifyListeners);
  }

  final CredentialsRepository _credentialsRepository;

  late final Command0<void> openSystemSettings;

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

  @override
  void dispose() {
    _credentialsRepository.removeListener(notifyListeners);
    openSystemSettings.dispose();
    super.dispose();
  }
}
