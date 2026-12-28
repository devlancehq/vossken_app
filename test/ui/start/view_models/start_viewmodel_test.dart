import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';

void main() {
  late AppFakes fakes;

  setUp(() {
    fakes = AppFakes();
    fakes.session
      ..state = VaultState.unknown
      ..onDisk = VaultState.locked;
  });

  test('finds the state of the vault at once', () async {
    final viewModel = fakes.start();
    addTearDown(viewModel.dispose);
    expect(viewModel.start.running, isTrue);
    await pumpEventQueue();
    expect(viewModel.start.running, isFalse);
    expect(fakes.session.state, VaultState.locked);
  });

  test('can try again after a failure', () async {
    fakes.session.failNext['load'] = const AppException(AppError.fileFailed);
    final viewModel = fakes.start();
    addTearDown(viewModel.dispose);
    await pumpEventQueue();
    expect(viewModel.start.result, isA<Error<VaultState>>());

    await viewModel.start.execute();
    expect(viewModel.start.result, isA<Ok<VaultState>>());
    expect(fakes.session.state, VaultState.locked);
  });
}
