import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/password_strength/password_strength.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/ui/onboarding/view_models/create_vault_viewmodel.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';
import '../../../../testing/fakes/repositories/session_repository_fake.dart';

void main() {
  group('CreateVaultViewModel', () {
    late AppFakes fakes;
    late CreateVaultViewModel viewModel;

    setUp(() {
      fakes = AppFakes();
      viewModel = fakes.createVault();
    });

    test('can create only with a fair password repeated exactly', () {
      viewModel.setPassword('abc123');
      viewModel.setRepeat('abc123');
      expect(viewModel.canCreate, isFalse);

      viewModel.setPassword('sunset fox river lantern');
      expect(viewModel.canCreate, isFalse);
      expect(viewModel.repeatMismatch, isTrue);

      viewModel.setRepeat('sunset fox river lantern');
      expect(viewModel.canCreate, isTrue);
      expect(viewModel.repeatMismatch, isFalse);
    });

    test('cannot create with a password the core would refuse', () {
      viewModel.setPassword('kT9#xQ2!');
      viewModel.setRepeat('kT9#xQ2!');
      expect(viewModel.strength, PasswordStrength.tooShort);
      expect(viewModel.canCreate, isFalse);
    });

    test('creates the vault and stores its Secret Key', () async {
      viewModel
        ..setPassword('sunset fox river lantern')
        ..setRepeat('sunset fox river lantern');
      await viewModel.create.execute();

      expect(viewModel.create.result, isA<Ok<void>>());
      expect(fakes.session.isUnlocked, isTrue);
      expect(
        fakes.session.password,
        utf8.encode('sunset fox river lantern'),
      );
      expect(
        fakes.secretKeys.stored,
        utf8.encode(SessionRepositoryFake.secretKey),
      );
    });

    test('keeps no vault when the Secret Key cannot be stored', () async {
      fakes.secretKeys.failNext['saveSecretKey'] = const AppException(
        AppError.secureStoreFailed,
      );
      viewModel
        ..setPassword('sunset fox river lantern')
        ..setRepeat('sunset fox river lantern');
      await viewModel.create.execute();

      expect(viewModel.create.result, isA<Error<void>>());
      expect(fakes.session.state, VaultState.none);
      expect(viewModel.canCreate, isTrue);
    });

    test('toggles password visibility and notifies listeners', () {
      var notified = 0;
      viewModel.addListener(() => notified++);

      expect(viewModel.obscurePassword, isTrue);
      viewModel.toggleObscurePassword();
      expect(viewModel.obscurePassword, isFalse);
      viewModel.toggleObscureRepeat();
      expect(viewModel.obscureRepeat, isFalse);
      expect(notified, 2);
    });
  });
}
