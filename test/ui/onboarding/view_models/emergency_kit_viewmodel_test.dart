import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/models/emergency_kit/emergency_kit_document.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/ui/onboarding/view_models/emergency_kit_viewmodel.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';
import '../../../../testing/fakes/repositories/session_repository_fake.dart';

void main() {
  const secretKey = SessionRepositoryFake.secretKey;
  late AppFakes fakes;

  setUp(() => fakes = AppFakes()..unlock());

  Future<EmergencyKitViewModel> open() async {
    final viewModel = fakes.emergencyKit();
    await pumpEventQueue();
    return viewModel;
  }

  test('can continue only while the key is confirmed as saved', () async {
    final viewModel = await open();
    expect(viewModel.visibleSecretKey, secretKey);
    expect(viewModel.canContinue, isFalse);

    viewModel.setSavedConfirmed(true);
    expect(viewModel.canContinue, isTrue);

    viewModel.setSavedConfirmed(false);
    expect(viewModel.canContinue, isFalse);
  });

  test('protects the screen while it is open', () async {
    final viewModel = await open();
    expect(fakes.screen.holders, 1);
    viewModel.dispose();
    expect(fakes.screen.holders, 0);
  });

  test('releases the protection when closed while loading', () async {
    fakes.emergencyKit().dispose();
    await pumpEventQueue();
    expect(fakes.screen.holders, 0);
  });

  test('shows no key on an unprotected screen, and can try again', () async {
    fakes.screen.failProtect = true;
    final viewModel = await open();
    expect(viewModel.load.result, isA<Error<void>>());
    expect(viewModel.hasSecretKey, isFalse);

    fakes.screen.failProtect = false;
    await viewModel.load.execute();
    expect(viewModel.visibleSecretKey, secretKey);
  });

  test('hides the key while the screen is captured', () async {
    final viewModel = await open();
    fakes.screen.isCaptured = true;
    expect(viewModel.visibleSecretKey, isNull);
    fakes.screen.isCaptured = false;
    expect(viewModel.visibleSecretKey, secretKey);
  });

  test('drops the key when the vault locks', () async {
    final viewModel = await open();
    fakes.session.state = VaultState.locked;
    expect(viewModel.hasSecretKey, isFalse);
  });

  test('copies the key as a secret', () async {
    final viewModel = await open();
    await viewModel.copy.execute();
    expect(fakes.clipboard.sensitive, secretKey);
    expect(viewModel.copied, isTrue);
  });

  test('does not claim a failed copy', () async {
    fakes.clipboard.failCopy = true;
    final viewModel = await open();
    await viewModel.copy.execute();
    expect(viewModel.copy.result, isA<Error<void>>());
    expect(viewModel.copied, isFalse);
  });

  test('saves the PDF as a system sheet', () async {
    final viewModel = await open();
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
    expect(fakes.kits.savedName, 'kit.pdf');
    expect(fakes.autoLock.sheets, 1);
  });
}
