import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/auto_lock/auto_lock_repository.dart';
import '../../../data/repositories/clipboard/clipboard_repository.dart';
import '../../../data/repositories/emergency_kit/emergency_kit_repository.dart';
import '../../../data/repositories/screen_protection/screen_protection_repository.dart';
import '../../../data/repositories/session/session_repository.dart';
import '../../../domain/errors.dart';
import '../../../domain/use_cases/vault/secret_key_read_use_case.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';
import '../../core/emergency_kit_pdf.dart';

class EmergencyKitViewModel extends ChangeNotifier {
  EmergencyKitViewModel({
    required this._secretKeyReadUseCase,
    required this._sessionRepository,
    required this._screenProtectionRepository,
    required this._clipboardRepository,
    required this._emergencyKitRepository,
    required this._autoLockRepository,
  }) {
    _sessionRepository.addListener(_onSessionChange);
    _screenProtectionRepository.addListener(notifyListeners);
    copy = Command0(_copy);
    savePdf = Command1(_savePdf);
    load = Command0(_load);
    unawaited(load.execute());
  }

  final SecretKeyReadUseCase _secretKeyReadUseCase;
  final SessionRepository _sessionRepository;
  final ScreenProtectionRepository _screenProtectionRepository;
  final ClipboardRepository _clipboardRepository;
  final EmergencyKitRepository _emergencyKitRepository;
  final AutoLockRepository _autoLockRepository;

  /// Protects the screen, then reads the Secret Key.
  late final Command0<void> load;
  late final Command0<void> copy;

  /// The value is false if the user cancelled.
  late final Command1<bool, EmergencyKitPdf> savePdf;

  String? _secretKey;
  bool _isProtected = false;
  bool _isDisposed = false;
  bool _copied = false;
  bool _savedConfirmed = false;

  bool get hasSecretKey => _secretKey != null;

  /// The Secret Key, or null while it may not be shown.
  String? get visibleSecretKey => isCaptured ? null : _secretKey;

  /// Whether the screen is being recorded or mirrored.
  bool get isCaptured => _screenProtectionRepository.isCaptured;

  bool get copied => _copied;

  /// True once the user confirms they saved the Secret Key.
  bool get savedConfirmed => _savedConfirmed;

  bool get canContinue => _savedConfirmed;

  void setSavedConfirmed(bool value) {
    _savedConfirmed = value;
    notifyListeners();
  }

  Future<Result<void>> _load() async {
    if (!_isProtected) {
      final protected = await _screenProtectionRepository.protect();
      if (protected is Error<void>) return protected;
      if (_isDisposed) {
        unawaited(_screenProtectionRepository.release());
        return const Result.ok(null);
      }
      _isProtected = true;
    }
    final read = await _secretKeyReadUseCase.read();
    if (_isDisposed) return const Result.ok(null);
    switch (read) {
      case Ok(:final value):
        _secretKey = value;
        notifyListeners();
        return const Result.ok(null);
      case Error(:final error):
        return Result.error(error);
    }
  }

  Future<Result<void>> _copy() async {
    final secretKey = _secretKey;
    if (secretKey == null) return _missing;
    final result = await _clipboardRepository.copySensitive(
      utf8.encode(secretKey),
    );
    if (result is Ok<void> && !_isDisposed) {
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
    if (_sessionRepository.isUnlocked) return;
    _secretKey = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _secretKey = null;
    _sessionRepository.removeListener(_onSessionChange);
    _screenProtectionRepository.removeListener(notifyListeners);
    if (_isProtected) unawaited(_screenProtectionRepository.release());
    load.dispose();
    copy.dispose();
    savePdf.dispose();
    super.dispose();
  }
}
