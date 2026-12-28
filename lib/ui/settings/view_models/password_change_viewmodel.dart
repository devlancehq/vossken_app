import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/auto_lock/auto_lock_repository.dart';
import '../../../data/repositories/biometric/biometric_repository.dart';
import '../../../domain/errors.dart';
import '../../../domain/models/biometric/biometric_support.dart';
import '../../../domain/models/password_strength/estimate_strength.dart';
import '../../../domain/models/password_strength/password_strength.dart';
import '../../../domain/use_cases/vault/password_change_use_case.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// Replaces the master password after the current one was checked.
class PasswordChangeViewModel extends ChangeNotifier {
  PasswordChangeViewModel({
    required this._passwordChangeUseCase,
    required this._autoLockRepository,
    required BiometricRepository biometricRepository,
  }) : turnsOffBiometrics = biometricRepository.isEnabled,
       biometricKind = biometricRepository.support.kind {
    change = Command0(_change);
  }

  final PasswordChangeUseCase _passwordChangeUseCase;
  final AutoLockRepository _autoLockRepository;

  /// Whether biometric unlock was on, which the change turns off.
  final bool turnsOffBiometrics;
  final BiometricKind biometricKind;

  /// Slow. The value is false if the current password is wrong.
  late final Command0<bool> change;

  String _current = '';
  String _next = '';
  String _repeat = '';
  PasswordStrength _strength = PasswordStrength.none;
  bool _obscureCurrent = true;
  bool _obscureNext = true;
  bool _obscureRepeat = true;
  bool _isCurrentWrong = false;

  bool get obscureCurrent => _obscureCurrent;
  bool get obscureNext => _obscureNext;
  bool get obscureRepeat => _obscureRepeat;

  /// How hard the new password is to guess.
  PasswordStrength get strength => _strength;

  /// Until the current password is edited.
  bool get isCurrentWrong => _isCurrentWrong;

  /// True if the new password is the current one.
  bool get isUnchanged => _next.isNotEmpty && _next == _current;

  /// True once the user has typed a repeat that differs from the password.
  bool get repeatMismatch => _repeat.isNotEmpty && _repeat != _next;

  bool get canChange =>
      _current.isNotEmpty &&
      _strength.isAcceptable &&
      _repeat == _next &&
      !isUnchanged;

  void setCurrent(String value) {
    _autoLockRepository.activity();
    if (value == _current) return;
    _current = value;
    _isCurrentWrong = false;
    notifyListeners();
  }

  void setNext(String value) {
    _autoLockRepository.activity();
    _next = value;
    _strength = estimateStrength(value);
    notifyListeners();
  }

  void setRepeat(String value) {
    _autoLockRepository.activity();
    _repeat = value;
    notifyListeners();
  }

  void toggleObscureCurrent() {
    _obscureCurrent = !_obscureCurrent;
    notifyListeners();
  }

  void toggleObscureNext() {
    _obscureNext = !_obscureNext;
    notifyListeners();
  }

  void toggleObscureRepeat() {
    _obscureRepeat = !_obscureRepeat;
    notifyListeners();
  }

  Future<Result<bool>> _change() async {
    final result = await _passwordChangeUseCase.change(
      utf8.encode(_current),
      utf8.encode(_next),
      utf8.encode(_repeat),
    );
    switch (result) {
      case Ok():
        _current = _next = _repeat = '';
        return const Result.ok(true);
      case Error(error: VosskenException(error: VosskenError.wrongPassword)):
        _isCurrentWrong = true;
        return const Result.ok(false);
      case Error(:final error):
        return Result.error(error);
    }
  }

  @override
  void dispose() {
    _current = _next = _repeat = '';
    change.dispose();
    super.dispose();
  }
}
