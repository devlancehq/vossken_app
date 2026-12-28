import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/auto_lock/auto_lock_repository.dart';
import '../../../domain/errors.dart';
import '../../../domain/models/biometric/biometric_prompt.dart';
import '../../../domain/use_cases/biometric/biometric_enable_use_case.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// Turns on biometric unlock after the master password was checked.
class BiometricEnableViewModel extends ChangeNotifier {
  BiometricEnableViewModel({
    required this._biometricEnableUseCase,
    required this._autoLockRepository,
  }) {
    enable = Command1(_enable);
  }

  final BiometricEnableUseCase _biometricEnableUseCase;
  final AutoLockRepository _autoLockRepository;

  /// Slow. The value is false if it is still off and the user can try again.
  late final Command1<bool, BiometricPrompt> enable;

  String _password = '';
  bool _obscurePassword = true;
  bool _isPasswordWrong = false;

  bool get obscurePassword => _obscurePassword;

  /// Until the password changes.
  bool get isPasswordWrong => _isPasswordWrong;

  bool get canEnable => _password.isNotEmpty;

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

  Future<Result<bool>> _enable(BiometricPrompt prompt) async {
    final result = await _autoLockRepository.whileSystemSheet(
      () => _biometricEnableUseCase.enable(utf8.encode(_password), prompt),
    );
    switch (result) {
      case Ok():
        _password = '';
        return const Result.ok(true);
      case Error(error: VosskenException(error: VosskenError.wrongPassword)):
        _isPasswordWrong = true;
        return const Result.ok(false);
      case Error(error: AppException(error: AppError.biometricCancelled)):
        return const Result.ok(false);
      case Error(:final error):
        return Result.error(error);
    }
  }

  @override
  void dispose() {
    _password = '';
    enable.dispose();
    super.dispose();
  }
}
