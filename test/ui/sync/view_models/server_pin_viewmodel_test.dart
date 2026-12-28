import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/sync/sync_phase.dart';
import 'package:vossken_app/ui/sync/view_models/server_pin_viewmodel.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';

void main() {
  const pin = 'sha256/YlmHooYeaSUZ8Bufwii4lyuw65t1FZb9zPYOUwYUR84=';
  late AppFakes fakes;
  late ServerPinViewModel viewModel;

  setUp(() {
    fakes = AppFakes()..unlock();
    fakes.sync.show(SyncPhase.identityChanged);
    viewModel = ServerPinViewModel(
      syncRepository: fakes.sync,
      autoLockRepository: fakes.autoLock,
    );
  });
  tearDown(() => viewModel.dispose());

  test('asks the server only about a whole pin', () async {
    expect(viewModel.canSave, isFalse);
    viewModel.setPin('sha256/short');
    await viewModel.save.execute();
    expect(viewModel.problem, ServerPinProblem.invalid);
    expect(fakes.log, isNot(contains('setPin')));
    viewModel.setPin(' $pin\n');
    expect(viewModel.problem, isNull);
    await viewModel.save.execute();
    expect((viewModel.save.result! as Ok<bool>).value, isTrue);
    expect(fakes.sync.pin, pin);
  });

  test('says what the user can correct', () async {
    viewModel.setPin(pin);
    for (final (error, problem) in const [
      (VosskenError.serverIdentityChanged, ServerPinProblem.wrong),
      (VosskenError.network, ServerPinProblem.unreachable),
      (VosskenError.serverUnsupported, ServerPinProblem.unsupportedServer),
      (VosskenError.serverError, ServerPinProblem.serverFailed),
      (VosskenError.tooManyRequests, ServerPinProblem.tooManyAttempts),
    ]) {
      fakes.sync.failNext['setPin'] = VosskenException(error, 'Test');
      await viewModel.save.execute();
      expect((viewModel.save.result! as Ok<bool>).value, isFalse);
      expect(viewModel.problem, problem);
    }
  });

  test('passes other failures on', () async {
    viewModel.setPin(pin);
    fakes.sync.failNext['setPin'] = const VosskenException(
      VosskenError.internal,
      'Test',
    );
    await viewModel.save.execute();
    expect(viewModel.save.result, isA<Error<bool>>());
    expect(viewModel.problem, isNull);
  });
}
