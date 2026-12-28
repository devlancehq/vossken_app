import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/auto_lock/auto_lock_repository.dart';
import '../../../domain/errors.dart';
import '../../../domain/use_cases/vault/vault_delete_use_case.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// Deletes the vault after the master password was checked.
class VaultDeleteViewModel extends ChangeNotifier {
  VaultDeleteViewModel({
    required this._vaultDeleteUseCase,
    required this._autoLockRepository,
  }) {
    delete = Command0(_delete);
  }

  final VaultDeleteUseCase _vaultDeleteUseCase;
  final AutoLockRepository _autoLockRepository;

  /// Slow. The value is false if the password is wrong. The vault locks on the
  /// way, which can dispose this view model before the end.
  late final Command0<bool> delete;

  String _password = '';
  bool _obscurePassword = true;
  bool _isPasswordWrong = false;
  Exception? _failure;

  bool get obscurePassword => _obscurePassword;

  /// Until the password changes.
  bool get isPasswordWrong => _isPasswordWrong;

  bool get canDelete => _password.isNotEmpty;

  /// What no password can fix. Also set after this was disposed.
  Exception? get failure => _failure;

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

  Future<Result<bool>> _delete() async {
    _failure = null;
    final result = await _vaultDeleteUseCase.delete(
      utf8.encode(_password),
      isConfirmed: true,
    );
    switch (result) {
      case Ok():
        _password = '';
        return const Result.ok(true);
      case Error(error: VosskenException(error: VosskenError.wrongPassword)):
        _isPasswordWrong = true;
        return const Result.ok(false);
      case Error(:final error):
        _failure = error;
        return Result.error(error);
    }
  }

  @override
  void dispose() {
    _password = '';
    delete.dispose();
    super.dispose();
  }
}
