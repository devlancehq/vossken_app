import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/emergency_kit/emergency_kit_document.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/ui/settings/view_models/secret_key_viewmodel.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';
import '../../../../testing/fakes/repositories/session_repository_fake.dart';

void main() {
  const secretKey = SessionRepositoryFake.secretKey;
  late AppFakes fakes;
  late SecretKeyViewModel viewModel;

  setUp(() {
    fakes = AppFakes()..unlock();
    viewModel = fakes.secretKeyViewModel();
  });

  Future<void> show() async {
    viewModel.setPassword('password');
    await viewModel.show.execute();
  }

  test('shows the key on a protected screen until it is hidden', () async {
    expect(viewModel.canShow, isFalse);
    expect(fakes.screen.holders, 0);
    await show();
    expect(viewModel.visibleSecretKey, secretKey);
    expect(fakes.screen.holders, 1);

    viewModel.hide();
    expect(viewModel.isShown, isFalse);
    expect(viewModel.canShow, isFalse);
    expect(fakes.screen.holders, 0);
  });

  test('shows nothing for a wrong password', () async {
    fakes.session.failNext['verifyPassword'] = const VosskenException(
      VosskenError.wrongPassword,
      'Test',
    );
    await show();
    expect(viewModel.isPasswordWrong, isTrue);
    expect(viewModel.isShown, isFalse);

    viewModel.setPassword('other');
    expect(viewModel.isPasswordWrong, isFalse);
  });

  test('forgets what was typed when it asks again', () {
    viewModel
      ..setPassword('password')
      ..toggleObscurePassword()
      ..startConfirming();
    expect(viewModel.canShow, isFalse);
    expect(viewModel.obscurePassword, isTrue);
  });

  test('shows nothing on an unprotected screen', () async {
    fakes.screen.failProtect = true;
    await show();
    expect(viewModel.show.result, isA<Error<bool>>());
    expect(viewModel.isShown, isFalse);
  });

  test('hides the key while the screen is captured', () async {
    await show();
    fakes.screen.isCaptured = true;
    expect(viewModel.visibleSecretKey, isNull);
    fakes.screen.isCaptured = false;
    expect(viewModel.visibleSecretKey, secretKey);
  });

  test('drops the key when the vault locks', () async {
    await show();
    fakes.session.state = VaultState.locked;
    expect(viewModel.isShown, isFalse);
    expect(fakes.screen.holders, 0);
  });

  test('releases the protection when closed', () async {
    await show();
    viewModel.dispose();
    expect(fakes.screen.holders, 0);
  });

  test('protects nothing when closed while checking', () async {
    viewModel.setPassword('password');
    final showing = viewModel.show.execute();
    viewModel.dispose();
    await showing;
    expect(fakes.screen.holders, 0);
  });

  test('copies the key as a secret', () async {
    await show();
    await viewModel.copy.execute();
    expect(fakes.clipboard.sensitive, secretKey);
    expect(viewModel.copied, isTrue);

    viewModel.hide();
    expect(viewModel.copied, isFalse);
    await viewModel.copy.execute();
    expect(viewModel.copy.result, isA<Error<void>>());
  });

  test('saves the PDF as a system sheet', () async {
    await show();
    await viewModel.savePdf.execute((
      fileName: 'kit.pdf',
      document: (secretKey) => EmergencyKitDocument(
        title: 'Kit',
        created: '',
        lead: '',
        secretKeyLabel: '',
        secretKey: secretKey,
        notes: const [],
      ),
    ));
    expect(fakes.kits.saved?.secretKey, secretKey);
    expect(fakes.autoLock.sheets, 1);
  });
}
