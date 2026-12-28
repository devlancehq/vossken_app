import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/ui/sync/view_models/join_vault_viewmodel.dart';
import 'package:vossken_app/ui/sync/view_models/sync_setup_viewmodel.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';

const _pin = 'sha256/YlmHooYeaSUZ8Bufwii4lyuw65t1FZb9zPYOUwYUR84=';
final _link =
    'vossken://server?url=https%3A%2F%2Fvault.example.com'
    '&pin=${Uri.encodeQueryComponent(_pin)}&invite=${'A' * 43}';

void main() {
  late AppFakes fakes;

  setUp(() => fakes = AppFakes()..session.state = VaultState.none);

  JoinVaultViewModel create() {
    final viewModel = JoinVaultViewModel(
      vaultSetupUseCase: fakes.vaultSetup,
      syncRepository: fakes.sync,
      scanQrUseCase: fakes.scanQr,
      serverLinkRepository: fakes.serverLinks,
      clipboardRepository: fakes.clipboard,
    );
    addTearDown(viewModel.dispose);
    return viewModel;
  }

  Future<JoinVaultViewModel> entered({String? vaultId}) async {
    final viewModel = create()
      ..setAddress('vault.example.com')
      ..setPin(_pin);
    await viewModel.check.execute();
    return viewModel
      ..showConfirm()
      ..setVaultId(vaultId ?? '7C3E 91A0 5BD4 2F68 E0B7 134D 8A9F 62C5')
      ..setPassword('right')
      ..setSecretKey(' V1-TEST ');
  }

  test('joins and leaves the vault unlocked', () async {
    final viewModel = await entered();
    viewModel.setDeviceName('My phone');
    expect(viewModel.canFinish, isTrue);

    await viewModel.finish.execute();

    expect((viewModel.finish.result! as Ok<bool>).value, isTrue);
    expect(fakes.session.state, VaultState.unlocked);
    expect(fakes.sync.log, contains('join'));
    expect(viewModel.canFinish, isFalse, reason: 'forgets the keys');
  });

  test('needs all three keys', () async {
    final viewModel = await entered();
    viewModel.setVaultId(' ');
    expect(viewModel.canFinish, isFalse);
    viewModel
      ..setVaultId('1')
      ..setSecretKey('');
    expect(viewModel.canFinish, isFalse);
    viewModel
      ..setSecretKey('V1')
      ..setPassword('');
    expect(viewModel.canFinish, isFalse);
  });

  test('sends nothing for an incomplete vault ID', () async {
    final viewModel = await entered(vaultId: '7c3e 91a0');
    await viewModel.finish.execute();
    expect(viewModel.problem, SyncSetupProblem.invalidVaultId);
    expect(fakes.sync.log, isNot(contains('join')));

    viewModel.setVaultId('7c3e');
    expect(viewModel.problem, isNull);
  });

  for (final (error, problem, step) in [
    (
      VosskenError.wrongPassword,
      SyncSetupProblem.wrongKeys,
      SyncSetupStep.confirm,
    ),
    (
      VosskenError.invalidArgument,
      SyncSetupProblem.invalidSecretKey,
      SyncSetupStep.confirm,
    ),
    (
      VosskenError.network,
      SyncSetupProblem.unreachable,
      SyncSetupStep.confirm,
    ),
    (
      VosskenError.serverIdentityChanged,
      SyncSetupProblem.wrongPin,
      SyncSetupStep.server,
    ),
  ]) {
    test('shows $error as $problem', () async {
      fakes.sync.failNext['join'] = VosskenException(error, 'Test');
      final viewModel = await entered();
      await viewModel.finish.execute();
      expect((viewModel.finish.result! as Ok<bool>).value, isFalse);
      expect(viewModel.problem, problem);
      expect(viewModel.step, step);
      expect(fakes.session.state, VaultState.none);
    });
  }

  test('says that there is a vault already', () async {
    fakes.sync.failNext['join'] = const VosskenException(
      VosskenError.conflict,
      'Test',
    );
    final viewModel = await entered();
    await viewModel.finish.execute();
    final error = (viewModel.finish.result! as Error<bool>).error;
    expect((error as AppException).error, AppError.vaultExists);
  });

  test('takes a setup link without its invite', () {
    fakes.serverLinks.accept(Uri.parse(_link));
    final viewModel = create();
    expect(viewModel.address, 'https://vault.example.com');
    expect(viewModel.pin, _pin);
    expect(viewModel.invite, isEmpty);
  });
}
