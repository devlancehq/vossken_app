import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/biometric/biometric_prompt.dart';
import 'package:vossken_app/ui/settings/view_models/biometric_enable_viewmodel.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';

void main() {
  late AppFakes fakes;
  late BiometricEnableViewModel viewModel;

  setUp(() {
    fakes = AppFakes()..unlock();
    viewModel = BiometricEnableViewModel(
      biometricEnableUseCase: fakes.biometricEnable,
      autoLockRepository: fakes.autoLock,
    );
    addTearDown(viewModel.dispose);
  });

  Future<Result<bool>?> enable() async {
    await viewModel.enable.execute(
      const BiometricPrompt(title: '', subtitle: '', reason: '', cancel: ''),
    );
    return viewModel.enable.result;
  }

  Matcher done(bool isOn) =>
      isA<Ok<bool>>().having((r) => r.value, 'value', isOn);

  test('turns it on and forgets the password', () async {
    expect(viewModel.canEnable, isFalse);
    viewModel.setPassword('right');
    expect(viewModel.canEnable, isTrue);
    expect(await enable(), done(true));
    expect(fakes.biometrics.isEnabled, isTrue);
    expect(viewModel.canEnable, isFalse);
  });

  test('says that the password is wrong until it changes', () async {
    fakes.session.failNext['biometricKey'] = const VosskenException(
      VosskenError.wrongPassword,
      'Test',
    );
    viewModel.setPassword('wrong');
    expect(await enable(), done(false));
    expect(viewModel.isPasswordWrong, isTrue);
    expect(fakes.biometrics.isEnabled, isFalse);

    viewModel.setPassword('wron');
    expect(viewModel.isPasswordWrong, isFalse);
  });

  test('stays off when the prompt is closed', () async {
    fakes.biometrics.failNext['enableBiometrics'] = const AppException(
      AppError.biometricCancelled,
    );
    viewModel.setPassword('right');
    expect(await enable(), done(false));
    expect(viewModel.isPasswordWrong, isFalse);
    expect(viewModel.canEnable, isTrue);
  });

  test('passes on any other failure', () async {
    fakes.biometrics.failNext['enableBiometrics'] = const AppException(
      AppError.biometricLockout,
    );
    viewModel.setPassword('right');
    expect(await enable(), isA<Error<bool>>());
  });
}
