import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/ui/settings/view_models/password_change_viewmodel.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';

void main() {
  const next = 'sunset fox river lantern';
  late AppFakes fakes;
  late PasswordChangeViewModel viewModel;

  PasswordChangeViewModel create() => PasswordChangeViewModel(
    passwordChangeUseCase: fakes.passwordChange,
    autoLockRepository: fakes.autoLock,
    biometricRepository: fakes.biometrics,
  );

  setUp(() {
    fakes = AppFakes()..unlock();
    viewModel = create();
    addTearDown(viewModel.dispose);
  });

  void fill({String current = 'old', String repeat = next}) => viewModel
    ..setCurrent(current)
    ..setNext(next)
    ..setRepeat(repeat);

  Future<Result<bool>?> change() async {
    await viewModel.change.execute();
    return viewModel.change.result;
  }

  Matcher done(bool isChanged) =>
      isA<Ok<bool>>().having((r) => r.value, 'value', isChanged);

  test('needs all three passwords', () {
    expect(viewModel.canChange, isFalse);
    fill(current: '');
    expect(viewModel.canChange, isFalse);
    fill(repeat: 'sunset');
    expect(viewModel.repeatMismatch, isTrue);
    expect(viewModel.canChange, isFalse);
    fill();
    expect(viewModel.repeatMismatch, isFalse);
    expect(viewModel.canChange, isTrue);
  });

  test('refuses a weak password', () {
    viewModel
      ..setCurrent('old')
      ..setNext('abc')
      ..setRepeat('abc');
    expect(viewModel.canChange, isFalse);
  });

  test('refuses the current password as the new one', () {
    fill(current: next);
    expect(viewModel.isUnchanged, isTrue);
    expect(viewModel.canChange, isFalse);
  });

  test('changes it and forgets what was typed', () async {
    fill();
    expect(await change(), done(true));
    expect(fakes.session.log, contains('changePassword'));
    expect(viewModel.canChange, isFalse);
  });

  test('says that the current one is wrong until it is edited', () async {
    fakes.session.failNext['changePassword'] = const VosskenException(
      VosskenError.wrongPassword,
      'Test',
    );
    fill();
    expect(await change(), done(false));
    expect(viewModel.isCurrentWrong, isTrue);
    expect(viewModel.canChange, isTrue);
    viewModel.setNext('$next two');
    expect(viewModel.isCurrentWrong, isTrue);
    viewModel.setCurrent('ol');
    expect(viewModel.isCurrentWrong, isFalse);
  });

  test('passes on any other failure and keeps what was typed', () async {
    fakes.session.failNext['changePassword'] = const VosskenException(
      VosskenError.locked,
      'Test',
    );
    fill();
    expect(await change(), isA<Error<bool>>());
    expect(viewModel.canChange, isTrue);
  });

  test('knows whether biometric unlock turns off', () {
    expect(viewModel.turnsOffBiometrics, isFalse);
    fakes.biometrics.stored = [5, 5];
    final other = create();
    addTearDown(other.dispose);
    expect(other.turnsOffBiometrics, isTrue);
  });
}
