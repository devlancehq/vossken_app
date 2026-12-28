import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/auto_lock/auto_lock_repository.dart';
import '../../../data/repositories/biometric/biometric_repository.dart';
import '../../../data/repositories/sync/sync_repository.dart';
import '../../../domain/errors.dart';
import '../../../domain/models/biometric/biometric_support.dart';
import '../../../domain/use_cases/sync/sync_relogin_use_case.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// Why sync needs the master password to go on.
enum SyncPasswordReason {
  /// The server refused this device's login. The password may have been
  /// changed on another device.
  loginNeeded,

  /// Another device signed this one out.
  signedOut,
}

/// Goes on with sync once the master password is entered.
class SyncPasswordViewModel extends ChangeNotifier {
  SyncPasswordViewModel({
    required this.reason,
    required this._syncReloginUseCase,
    required this._syncRepository,
    required this._biometricRepository,
    required this._autoLockRepository,
  }) {
    submit = Command0(_submit);
  }

  final SyncPasswordReason reason;
  final SyncReloginUseCase _syncReloginUseCase;
  final SyncRepository _syncRepository;
  final BiometricRepository _biometricRepository;
  final AutoLockRepository _autoLockRepository;

  /// Slow. The value is false if it failed, see [problem].
  late final Command0<bool> submit;

  bool _disposed = false;
  String _password = '';
  bool _obscurePassword = true;
  Exception? _problem;

  bool get obscurePassword => _obscurePassword;

  /// Of the last try. Null again once the password changes.
  Exception? get problem => _problem;

  bool get canSubmit => _password.isNotEmpty;

  /// The kind of biometric unlock that this turns off, or null.
  late final BiometricKind? endingBiometrics =
      reason == SyncPasswordReason.loginNeeded &&
          _biometricRepository.isEnabled
      ? _biometricRepository.support.kind
      : null;

  void setPassword(String value) {
    _autoLockRepository.activity();
    if (value == _password) return;
    _password = value;
    _problem = null;
    notifyListeners();
  }

  void toggleObscurePassword() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  Future<Result<bool>> _submit() async {
    _problem = null;
    final password = utf8.encode(_password);
    final result = await switch (reason) {
      SyncPasswordReason.loginNeeded => _syncReloginUseCase.relogin(password),
      SyncPasswordReason.signedOut => _syncRepository.rejoin(password),
    };
    switch (result) {
      case Ok() ||
          // Sync goes on. The next run logs in with the vault's own key.
          Error(error: AppException(error: AppError.syncLoginStoreFailed)):
        _password = '';
        return const Result.ok(true);
      case Error(:final error):
        _problem = error;
        if (!_disposed) notifyListeners();
        return const Result.ok(false);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _password = '';
    submit.dispose();
    super.dispose();
  }
}
