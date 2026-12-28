import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/biometric/biometric_repository.dart';
import '../../../data/repositories/sync/sync_repository.dart';
import '../../../domain/errors.dart';
import '../../../domain/models/biometric/biometric_gate.dart';
import '../../../domain/models/biometric/biometric_prompt.dart';
import '../../../domain/models/biometric/biometric_support.dart';
import '../../../domain/models/vault/unlock_outcome.dart';
import '../../../domain/use_cases/biometric/biometric_unlock_use_case.dart';
import '../../../domain/use_cases/vault/vault_unlock_use_case.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// Why the entered values didn't unlock the vault.
enum UnlockProblem {
  wrongPassword,

  /// With a typed Secret Key, there is no telling which of the two is wrong.
  wrongPasswordOrSecretKey,

  /// The Secret Key has a typo.
  invalidSecretKey,

  /// The password doesn't open this device's copy, and the server couldn't
  /// say whether it is a new one.
  notChecked,
}

class UnlockViewModel extends ChangeNotifier {
  UnlockViewModel({
    required this._vaultUnlockUseCase,
    required this._biometricUnlockUseCase,
    required this._biometricRepository,
    required this._syncRepository,
  }) {
    unlock = Command0(_unlock);
    unlockWithBiometrics = Command1(_unlockWithBiometrics);
  }

  final VaultUnlockUseCase _vaultUnlockUseCase;
  final BiometricUnlockUseCase _biometricUnlockUseCase;
  final BiometricRepository _biometricRepository;
  final SyncRepository _syncRepository;

  /// Slow. The value is false if the user has to enter something else, see
  /// [problem] and [needsSecretKey].
  late final Command0<bool> unlock;

  /// Shows the system prompt. The value is false if the master password is
  /// needed instead.
  late final Command1<bool, BiometricPrompt> unlockWithBiometrics;

  bool _disposed = false;
  BiometricGate _gate = const BiometricGate.off();

  String _password = '';
  String _secretKey = '';
  bool _obscurePassword = true;
  bool _needsSecretKey = false;
  bool _mayHaveNewPassword = false;
  UnlockProblem? _problem;

  bool get obscurePassword => _obscurePassword;

  /// This device has no usable Secret Key, so the user has to enter it.
  bool get needsSecretKey => _needsSecretKey;

  /// Whether the master password may have been changed on another device.
  /// False until [loadSync] is done.
  bool get mayHaveNewPassword => _mayHaveNewPassword;

  UnlockProblem? get problem => _problem;

  BiometricKind get biometricKind => _biometricRepository.support.kind;

  /// False until [loadBiometrics] is done.
  bool get canUseBiometrics => !_needsSecretKey && _gate is BiometricReady;

  /// Why biometrics can't be used this time. Null if there is nothing to say.
  BiometricReason? get biometricReason => switch (_gate) {
    BiometricPasswordRequired(:final reason) when !_needsSecretKey => reason,
    _ => null,
  };

  bool get canUnlock =>
      _password.isNotEmpty && (!_needsSecretKey || _secretKey.isNotEmpty);

  void setPassword(String value) {
    _password = value;
    _problem = null;
    notifyListeners();
  }

  void setSecretKey(String value) {
    _secretKey = value.trim();
    _problem = null;
    notifyListeners();
  }

  void toggleObscurePassword() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  Future<void> loadBiometrics() async {
    final gate = await _biometricRepository.gate();
    if (_disposed) return;
    _gate = gate;
    notifyListeners();
  }

  Future<void> loadSync() async {
    final result = await _syncRepository.refreshStatus();
    if (_disposed) return;
    if (result case Ok(:final value)) {
      _mayHaveNewPassword = value.on && value.loginNeeded;
      notifyListeners();
    }
  }

  static bool _isAboutServer(Exception error) =>
      error is VosskenException &&
      switch (error.error) {
        VosskenError.network ||
        VosskenError.serverIdentityChanged ||
        VosskenError.serverUnsupported ||
        VosskenError.serverError ||
        VosskenError.tooManyRequests ||
        VosskenError.signedOut => true,
        _ => false,
      };

  Future<Result<bool>> _unlockWithBiometrics(BiometricPrompt prompt) async {
    _problem = null;
    switch (await _biometricUnlockUseCase.unlock(prompt)) {
      case Ok():
        _password = _secretKey = '';
        return const Result.ok(true);
      case Error(error: AppException(error: AppError.biometricCancelled)):
        return const Result.ok(false);
      case Error(
        error: AppException(
          error: AppError.secretKeyMissing || AppError.secretKeyUnusable,
        ),
      ):
        _needsSecretKey = true;
        return const Result.ok(false);
      case Error(:final error):
        await loadBiometrics();
        // The screen already says why the password is needed.
        return biometricReason == null
            ? Result.error(error)
            : const Result.ok(false);
    }
  }

  Future<Result<bool>> _unlock() async {
    _problem = null;
    final result = await _vaultUnlockUseCase.unlock(
      utf8.encode(_password),
      typedSecretKey: _needsSecretKey ? utf8.encode(_secretKey) : null,
    );
    switch (result) {
      case Ok(value: Unlocked()):
        _password = _secretKey = '';
        return const Result.ok(true);
      case Ok(value: NeedsSecretKey()):
        _needsSecretKey = true;
      case Error(error: VosskenException(error: VosskenError.wrongPassword)):
        _problem = _needsSecretKey
            ? UnlockProblem.wrongPasswordOrSecretKey
            : UnlockProblem.wrongPassword;
      case Error(error: VosskenException(error: VosskenError.invalidArgument))
          when _needsSecretKey:
        _problem = UnlockProblem.invalidSecretKey;
      case Error(:final error) when _isAboutServer(error):
        _problem = UnlockProblem.notChecked;
      case Error(:final error):
        return Result.error(error);
    }
    return const Result.ok(false);
  }

  @override
  void dispose() {
    _disposed = true;
    _password = _secretKey = '';
    unlockWithBiometrics.dispose();
    unlock.dispose();
    super.dispose();
  }
}
