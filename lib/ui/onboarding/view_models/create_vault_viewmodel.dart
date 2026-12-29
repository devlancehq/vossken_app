import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../config/privacy_policy.dart';
import '../../../data/repositories/link/link_repository.dart';
import '../../../domain/models/password_strength/estimate_strength.dart';
import '../../../domain/models/password_strength/password_strength.dart';
import '../../../domain/use_cases/vault/vault_setup_use_case.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

class CreateVaultViewModel extends ChangeNotifier {
  CreateVaultViewModel({
    required this._vaultSetupUseCase,
    required this._linkRepository,
  }) {
    create = Command0(_create);
    openPrivacyPolicy = Command0(
      () => _linkRepository.open(privacyPolicyLink),
    );
  }

  final VaultSetupUseCase _vaultSetupUseCase;
  final LinkRepository _linkRepository;

  /// Creates the vault and leaves it unlocked. Slow.
  late final Command0<void> create;

  /// Opens it in the browser.
  late final Command0<void> openPrivacyPolicy;

  String _password = '';
  String _repeat = '';
  PasswordStrength _strength = PasswordStrength.none;
  bool _obscurePassword = true;
  bool _obscureRepeat = true;

  bool get obscurePassword => _obscurePassword;
  bool get obscureRepeat => _obscureRepeat;

  PasswordStrength get strength => _strength;

  /// True once the user has typed a repeat that differs from the password.
  bool get repeatMismatch => _repeat.isNotEmpty && _repeat != _password;

  bool get canCreate => _strength.isAcceptable && _repeat == _password;

  void setPassword(String value) {
    _password = value;
    _strength = estimateStrength(value);
    notifyListeners();
  }

  void setRepeat(String value) {
    _repeat = value;
    notifyListeners();
  }

  Future<Result<void>> _create() async {
    final created = await _vaultSetupUseCase.create(
      utf8.encode(_password),
      utf8.encode(_repeat),
    );
    switch (created) {
      case Ok():
        _password = _repeat = '';
        return const Result.ok(null);
      case Error(:final error):
        return Result.error(error);
    }
  }

  @override
  void dispose() {
    create.dispose();
    openPrivacyPolicy.dispose();
    super.dispose();
  }

  void toggleObscurePassword() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  void toggleObscureRepeat() {
    _obscureRepeat = !_obscureRepeat;
    notifyListeners();
  }
}
