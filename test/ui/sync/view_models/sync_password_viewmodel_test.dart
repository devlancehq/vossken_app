import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/sync/sync_phase.dart';
import 'package:vossken_app/ui/sync/view_models/sync_password_viewmodel.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';

void main() {
  late AppFakes fakes;

  setUp(() => fakes = AppFakes()..unlock());

  SyncPasswordViewModel open(SyncPasswordReason reason) {
    final viewModel = SyncPasswordViewModel(
      reason: reason,
      syncReloginUseCase: fakes.syncRelogin,
      syncRepository: fakes.sync,
      biometricRepository: fakes.biometrics,
      autoLockRepository: fakes.autoLock,
    );
    addTearDown(viewModel.dispose);
    return viewModel;
  }

  for (final (reason, call) in const [
    (SyncPasswordReason.loginNeeded, 'relogin'),
    (SyncPasswordReason.signedOut, 'rejoin'),
  ]) {
    test('goes on after ${reason.name}', () async {
      fakes.sync.show(
        reason == SyncPasswordReason.loginNeeded
            ? SyncPhase.loginNeeded
            : SyncPhase.signedOut,
      );
      final viewModel = open(reason);
      expect(viewModel.canSubmit, isFalse);
      viewModel.setPassword('wrong');
      const error = VosskenException(VosskenError.wrongPassword, 'Test');
      fakes.sync.failNext[call] = error;
      await viewModel.submit.execute();
      expect((viewModel.submit.result! as Ok<bool>).value, isFalse);
      expect(viewModel.problem, error);

      viewModel.setPassword('right');
      expect(viewModel.problem, isNull);
      await viewModel.submit.execute();
      expect((viewModel.submit.result! as Ok<bool>).value, isTrue);
      expect(fakes.log, contains(call));
      expect(viewModel.canSubmit, isFalse, reason: 'the password is cleared');
    });
  }

  test('goes on when only the login could not be stored', () async {
    fakes.sync.failNext['relogin'] = const AppException(
      AppError.syncLoginStoreFailed,
    );
    final viewModel = open(SyncPasswordReason.loginNeeded)
      ..setPassword('right');
    await viewModel.submit.execute();
    expect((viewModel.submit.result! as Ok<bool>).value, isTrue);
  });
}
