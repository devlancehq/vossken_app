import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/ui/settings/view_models/vault_delete_viewmodel.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';

void main() {
  late AppFakes fakes;

  VaultDeleteViewModel create() {
    fakes = AppFakes()..unlock();
    fakes.session.password = 'right'.codeUnits;
    return VaultDeleteViewModel(
      vaultDeleteUseCase: fakes.vaultDelete,
      autoLockRepository: fakes.autoLock,
    );
  }

  Matcher done(bool isDeleted) =>
      isA<Ok<bool>>().having((r) => r.value, 'value', isDeleted);

  test('deletes the vault and forgets the password', () async {
    final viewModel = create();
    addTearDown(viewModel.dispose);
    expect(viewModel.canDelete, isFalse);
    viewModel.setPassword('right');
    expect(viewModel.canDelete, isTrue);
    await viewModel.delete.execute();
    expect(viewModel.delete.result, done(true));
    expect(viewModel.canDelete, isFalse);
    expect(fakes.session.state, VaultState.none);
  });

  test('says that the password is wrong until it changes', () async {
    final viewModel = create();
    addTearDown(viewModel.dispose);
    viewModel.setPassword('wrong');
    await viewModel.delete.execute();
    expect(viewModel.delete.result, done(false));
    expect(viewModel.isPasswordWrong, isTrue);
    expect(viewModel.failure, isNull);
    expect(fakes.session.isUnlocked, isTrue);

    viewModel.setPassword('wron');
    expect(viewModel.isPasswordWrong, isFalse);
  });

  test('finishes and keeps the failure after it was disposed', () async {
    final viewModel = create()..setPassword('right');
    fakes.secretKeys.failNext['deleteSecretKey'] = const AppException(
      AppError.secureStoreFailed,
    );
    final deleting = viewModel.delete.execute();
    viewModel.dispose();
    await deleting;
    expect(fakes.session.state, VaultState.none);
    expect(fakes.log, contains('clearClipboard'));
    expect(viewModel.failure, isA<AppException>());
  });
}
