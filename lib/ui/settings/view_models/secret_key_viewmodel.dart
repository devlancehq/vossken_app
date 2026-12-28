import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/auto_lock/auto_lock_repository.dart';
import '../../../data/repositories/clipboard/clipboard_repository.dart';
import '../../../data/repositories/emergency_kit/emergency_kit_repository.dart';
import '../../../data/repositories/screen_protection/screen_protection_repository.dart';
import '../../../data/repositories/session/session_repository.dart';
import '../../../data/repositories/settings/settings_repository.dart';
import '../../../domain/errors.dart';
import '../../../domain/models/settings/clipboard_expiry.dart';
import '../../../domain/use_cases/vault/secret_key_read_use_case.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';
import '../../core/emergency_kit_pdf.dart';

/// Shows the Secret Key for a short time after the master password was
/// checked.
class SecretKeyViewModel extends ChangeNotifier {
  SecretKeyViewModel({
    required this._secretKeyReadUseCase,
    required this._sessionRepository,
    required this._screenProtectionRepository,
    required this._clipboardRepository,
    required this._emergencyKitRepository,
    required this._autoLockRepository,
    required this._settingsRepository,
  }) {
    _sessionRepository.addListener(_onSessionChange);
    _screenProtectionRepository.addListener(notifyListeners);
    show = Command0(_show);
    copy = Command0(_copy);
    savePdf = Command1(_savePdf);
  }

  /// How long the Secret Key stays visible.
  static const shownFor = Duration(seconds: 60);

  final SecretKeyReadUseCase _secretKeyReadUseCase;
  final SessionRepository _sessionRepository;
  final ScreenProtectionRepository _screenProtectionRepository;
  final ClipboardRepository _clipboardRepository;
  final EmergencyKitRepository _emergencyKitRepository;
  final AutoLockRepository _autoLockRepository;
  final SettingsRepository _settingsRepository;

  /// Slow. Checks the typed password and protects the screen first. The value
  /// is false if the password is wrong.
  late final Command0<bool> show;
  late final Command0<void> copy;

  /// The value is false if the user cancelled.
  late final Command1<bool, EmergencyKitPdf> savePdf;

  String _password = '';
  bool _obscurePassword = true;
  bool _isPasswordWrong = false;
  String? _secretKey;
  Timer? _hideTimer;
  bool _isProtected = false;
  bool _isDisposed = false;
  bool _copied = false;

  bool get obscurePassword => _obscurePassword;

  /// Until the password changes.
  bool get isPasswordWrong => _isPasswordWrong;

  bool get canShow => _password.isNotEmpty;

  bool get isShown => _secretKey != null;

  /// The Secret Key, or null while it may not be shown.
  String? get visibleSecretKey => isCaptured ? null : _secretKey;

  /// Whether the screen is being recorded or mirrored.
  bool get isCaptured => _screenProtectionRepository.isCaptured;

  bool get copied => _copied;

  ClipboardExpiry get clipboardExpiry =>
      _settingsRepository.settings.clipboardExpiry;

  /// Forgets what was typed before.
  void startConfirming() {
    _password = '';
    _obscurePassword = true;
    _isPasswordWrong = false;
    notifyListeners();
  }

  void setPassword(String value) {
    _autoLockRepository.activity();
    if (value == _password) return;
    _password = value;
    _isPasswordWrong = false;
    notifyListeners();
  }

  void toggleObscurePassword() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  void hide() {
    if (!isShown) return;
    _drop();
    notifyListeners();
  }

  Future<Result<bool>> _show() async {
    final read = await _secretKeyReadUseCase.readWithPassword(
      utf8.encode(_password),
    );
    if (_isDisposed) return const Result.ok(false);
    switch (read) {
      case Error(error: VosskenException(error: VosskenError.wrongPassword)):
        _isPasswordWrong = true;
        return const Result.ok(false);
      case Error(:final error):
        return Result.error(error);
      case Ok(:final value):
        if (!_isProtected) {
          final protected = await _screenProtectionRepository.protect();
          if (protected is Error<void>) return Result.error(protected.error);
          _isProtected = true;
        }
        // Both can happen while the screen gets its protection.
        if (_isDisposed || !_sessionRepository.isUnlocked) {
          _drop();
          return const Result.ok(false);
        }
        _password = '';
        _secretKey = value;
        _hideTimer = Timer(shownFor, hide);
        notifyListeners();
        return const Result.ok(true);
    }
  }

  Future<Result<void>> _copy() async {
    final secretKey = _secretKey;
    if (secretKey == null) return _missing;
    final result = await _clipboardRepository.copySensitive(
      utf8.encode(secretKey),
    );
    if (result is Ok<void> && isShown) {
      _copied = true;
      notifyListeners();
    }
    return result;
  }

  Future<Result<bool>> _savePdf(EmergencyKitPdf pdf) async {
    final secretKey = _secretKey;
    if (secretKey == null) return _missing;
    return _autoLockRepository.whileSystemSheet(
      () => _emergencyKitRepository.savePdf(
        pdf.document(secretKey),
        suggestedName: pdf.fileName,
      ),
    );
  }

  static const _missing = Result<Never>.error(
    AppException(AppError.secretKeyMissing),
  );

  void _onSessionChange() {
    if (!_sessionRepository.isUnlocked) hide();
  }

  void _drop() {
    _hideTimer?.cancel();
    _secretKey = null;
    _copied = false;
    if (!_isProtected) return;
    _isProtected = false;
    unawaited(_screenProtectionRepository.release());
  }

  @override
  void dispose() {
    _isDisposed = true;
    _password = '';
    _drop();
    _sessionRepository.removeListener(_onSessionChange);
    _screenProtectionRepository.removeListener(notifyListeners);
    show.dispose();
    copy.dispose();
    savePdf.dispose();
    super.dispose();
  }
}
