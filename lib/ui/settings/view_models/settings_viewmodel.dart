import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../config/privacy_policy.dart';
import '../../../data/repositories/auto_lock/auto_lock_repository.dart';
import '../../../data/repositories/biometric/biometric_repository.dart';
import '../../../data/repositories/clipboard/clipboard_repository.dart';
import '../../../data/repositories/credentials/credentials_repository.dart';
import '../../../data/repositories/link/link_repository.dart';
import '../../../data/repositories/screen_protection/screen_protection_repository.dart';
import '../../../data/repositories/session/session_repository.dart';
import '../../../data/repositories/settings/settings_repository.dart';
import '../../../data/repositories/sync/sync_repository.dart';
import '../../../domain/models/biometric/biometric_support.dart';
import '../../../domain/models/credentials/provider_status.dart';
import '../../../domain/models/settings/app_theme_mode.dart';
import '../../../domain/models/settings/auto_lock.dart';
import '../../../domain/models/settings/clipboard_expiry.dart';
import '../../../domain/models/sync/sync_phase.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// Shows the settings and puts changes into effect at once.
class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({
    required this._settingsRepository,
    required this._autoLockRepository,
    required this._clipboardRepository,
    required this._screenProtectionRepository,
    required this._sessionRepository,
    required this._biometricRepository,
    required this._syncRepository,
    required this._credentialsRepository,
    required this._linkRepository,
  }) {
    lock = Command0(_sessionRepository.lock);
    turnOffBiometrics = Command0(_biometricRepository.disable);
    setThemeMode = Command1(_settingsRepository.setThemeMode);
    setAutoLock = Command1(_setAutoLock);
    setClipboardExpiry = Command1(_setClipboardExpiry);
    setBlockScreenshots = Command1(_setBlockScreenshots);
    openPrivacyPolicy = Command0(
      () => _linkRepository.open(privacyPolicyLink),
    );
    _settingsRepository.addListener(notifyListeners);
    _screenProtectionRepository.addListener(notifyListeners);
    _biometricRepository.addListener(notifyListeners);
    _syncRepository.addListener(notifyListeners);
    _credentialsRepository.addListener(notifyListeners);
  }

  final SettingsRepository _settingsRepository;
  final AutoLockRepository _autoLockRepository;
  final ClipboardRepository _clipboardRepository;
  final ScreenProtectionRepository _screenProtectionRepository;
  final SessionRepository _sessionRepository;
  final BiometricRepository _biometricRepository;
  final SyncRepository _syncRepository;
  final CredentialsRepository _credentialsRepository;
  final LinkRepository _linkRepository;

  /// The router leaves the settings as soon as the vault is locked.
  late final Command0<void> lock;
  late final Command0<void> turnOffBiometrics;
  late final Command1<void, AppThemeMode> setThemeMode;
  late final Command1<void, AutoLock> setAutoLock;
  late final Command1<void, ClipboardExpiry> setClipboardExpiry;
  late final Command1<void, bool> setBlockScreenshots;

  /// Opens it in the browser.
  late final Command0<void> openPrivacyPolicy;

  late final List<Command<void>> commands = [
    lock,
    turnOffBiometrics,
    setThemeMode,
    setAutoLock,
    setClipboardExpiry,
    setBlockScreenshots,
    openPrivacyPolicy,
  ];

  BiometricKind get biometricKind => _biometricRepository.support.kind;

  bool get isBiometricUnlockOn => _biometricRepository.isEnabled;

  /// False on a device without usable biometrics.
  bool get hasBiometrics =>
      isBiometricUnlockOn ||
      _biometricRepository.support.availability !=
          BiometricAvailability.unavailable;

  /// Turning it off is always possible.
  bool get canChangeBiometrics =>
      isBiometricUnlockOn ||
      _biometricRepository.support.availability ==
          BiometricAvailability.available;

  /// Whether this device can use the vault's logins or passkeys on websites,
  /// or can say why not.
  bool get showsProvider =>
      _credentialsRepository.status.supported || isSystemTooOld;

  bool get isSystemTooOld => _credentialsRepository.status.isSystemTooOld;

  bool get isPasskeyProviderOn =>
      _credentialsRepository.status.passkeysEnabled;

  ProviderState get providerState => _credentialsRepository.status.state;

  SyncPhase get syncPhase => _syncRepository.phase;

  /// Whether the last sync run failed.
  bool get hasSyncProblem => _syncRepository.problem != null;

  /// Empty while sync is off.
  String get syncHost =>
      _syncRepository.status.on ? _syncRepository.status.host : '';

  /// How many records from the server couldn't be opened.
  int get syncQuarantined => _syncRepository.status.quarantined;

  AppThemeMode get themeMode => _settingsRepository.settings.themeMode;

  AutoLock get autoLock => _settingsRepository.settings.autoLock;

  ClipboardExpiry get clipboardExpiry =>
      _settingsRepository.settings.clipboardExpiry;

  /// Null if none was exported on this device.
  DateTime? get lastBackup => _settingsRepository.settings.lastBackup;

  bool get blockScreenshots =>
      !canChangeScreenshots || _settingsRepository.settings.blockScreenshots;

  /// False where the system blocks them whatever the setting says.
  bool get canChangeScreenshots => !_screenProtectionRepository.isAppWideFixed;

  /// Reads what the user can change in the system settings while the app is
  /// open.
  Future<void> loadSystemSettings() => Future.wait([
    _biometricRepository.load(),
    _credentialsRepository.refresh(),
  ]);

  Future<Result<void>> _setAutoLock(AutoLock autoLock) {
    _autoLockRepository.setTimeout(autoLock.timeout);
    return _settingsRepository.setAutoLock(autoLock);
  }

  Future<Result<void>> _setClipboardExpiry(ClipboardExpiry expiry) {
    _clipboardRepository.setExpiry(expiry.duration);
    return _settingsRepository.setClipboardExpiry(expiry);
  }

  Future<Result<void>> _setBlockScreenshots(bool enabled) async {
    final result = await _screenProtectionRepository.setAppWide(
      enabled: enabled,
    );
    // The setting never promises a protection that isn't there.
    if (result is Error<void>) return result;
    return _settingsRepository.setBlockScreenshots(enabled: enabled);
  }

  @override
  void dispose() {
    _settingsRepository.removeListener(notifyListeners);
    _screenProtectionRepository.removeListener(notifyListeners);
    _biometricRepository.removeListener(notifyListeners);
    _syncRepository.removeListener(notifyListeners);
    _credentialsRepository.removeListener(notifyListeners);
    for (final command in commands) {
      command.dispose();
    }
    super.dispose();
  }
}
