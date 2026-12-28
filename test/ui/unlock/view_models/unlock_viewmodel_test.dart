import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/biometric/biometric_gate.dart';
import 'package:vossken_app/domain/models/biometric/biometric_prompt.dart';
import 'package:vossken_app/domain/models/sync/sync_phase.dart';
import 'package:vossken_app/domain/models/sync/sync_status.dart';
import 'package:vossken_app/ui/unlock/view_models/unlock_viewmodel.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';

void main() {
  late AppFakes fakes;
  late UnlockViewModel viewModel;

  setUp(() {
    fakes = AppFakes()..lockedVault();
    viewModel = fakes.unlockVault();
    addTearDown(viewModel.dispose);
  });

  Future<Result<bool>?> unlock() async {
    await viewModel.unlock.execute();
    return viewModel.unlock.result;
  }

  Matcher done(bool unlocked) =>
      isA<Ok<bool>>().having((r) => r.value, 'value', unlocked);

  test('unlocks with the right password', () async {
    expect(viewModel.canUnlock, isFalse);
    viewModel.setPassword('right');
    expect(viewModel.canUnlock, isTrue);

    expect(await unlock(), done(true));
    expect(fakes.session.isUnlocked, isTrue);
    expect(viewModel.canUnlock, isFalse, reason: 'the password is cleared');
  });

  test('says that the password is wrong until it is changed', () async {
    viewModel.setPassword('wrong');
    expect(await unlock(), done(false));
    expect(viewModel.problem, UnlockProblem.wrongPassword);
    expect(viewModel.canUnlock, isTrue);

    viewModel.setPassword('wron');
    expect(viewModel.problem, isNull);
  });

  test('says when a new password could not be checked', () async {
    await viewModel.loadSync();
    expect(viewModel.mayHaveNewPassword, isFalse);
    fakes.sync.show(
      SyncPhase.loginNeeded,
      status: const SyncStatus(on: true, loginNeeded: true),
    );
    await viewModel.loadSync();
    expect(viewModel.mayHaveNewPassword, isTrue);

    fakes.sync.failNext['relogin'] = const VosskenException(
      VosskenError.network,
      'Test',
    );
    viewModel.setPassword('new');
    expect(await unlock(), done(false));
    expect(viewModel.problem, UnlockProblem.notChecked);
  });

  test('asks for a missing Secret Key and stores it', () async {
    fakes.secretKeys.stored = null;
    viewModel.setPassword('right');
    expect(await unlock(), done(false));
    expect(viewModel.needsSecretKey, isTrue);
    expect(viewModel.problem, isNull);
    expect(viewModel.canUnlock, isFalse);

    viewModel.setSecretKey(' V1-KEY\n');
    expect(await unlock(), done(true));
    expect(fakes.secretKeys.stored, 'V1-KEY'.codeUnits);
  });

  test('tells a typo in the Secret Key from a wrong one', () async {
    fakes.secretKeys.stored = null;
    viewModel.setPassword('wrong');
    await unlock();
    viewModel.setSecretKey('V1-KEY');

    expect(await unlock(), done(false));
    expect(viewModel.problem, UnlockProblem.wrongPasswordOrSecretKey);

    viewModel.setPassword('right');
    fakes.session.failNext['unlock'] = const VosskenException(
      VosskenError.invalidArgument,
      'Test',
    );
    expect(await unlock(), done(false));
    expect(viewModel.problem, UnlockProblem.invalidSecretKey);
    expect(fakes.secretKeys.stored, isNull);
  });

  group('biometrics', () {
    const prompt = BiometricPrompt(
      title: '',
      subtitle: '',
      reason: '',
      cancel: '',
    );

    setUp(() {
      fakes.biometrics
        ..gateValue = const BiometricGate.ready()
        ..stored = [5, 5];
    });

    Future<Result<bool>?> unlockWithBiometrics() async {
      await viewModel.unlockWithBiometrics.execute(prompt);
      return viewModel.unlockWithBiometrics.result;
    }

    void fail(AppError error) =>
        fakes.biometrics.failNext['biometricPrompt'] = AppException(error);

    test('unlock the vault', () async {
      expect(viewModel.canUseBiometrics, isFalse, reason: 'not loaded yet');
      await viewModel.loadBiometrics();
      expect(viewModel.canUseBiometrics, isTrue);

      expect(await unlockWithBiometrics(), done(true));
      expect(fakes.session.isUnlocked, isTrue);
    });

    test('leave the password when the prompt is closed', () async {
      await viewModel.loadBiometrics();
      fail(AppError.biometricCancelled);
      expect(await unlockWithBiometrics(), done(false));
      expect(viewModel.canUseBiometrics, isTrue);
      expect(fakes.session.isUnlocked, isFalse);
    });

    test('say why the password is needed after a failure', () async {
      await viewModel.loadBiometrics();
      fail(AppError.biometricLockout);
      fakes.biometrics.gateValue = const BiometricGate.ready();
      final command = viewModel.unlockWithBiometrics.execute(prompt);
      fakes.biometrics.gateValue = const BiometricGate.passwordRequired(
        BiometricReason.lockout,
      );
      await command;
      expect(viewModel.unlockWithBiometrics.result, done(false));
      expect(viewModel.canUseBiometrics, isFalse);
      expect(viewModel.biometricReason, BiometricReason.lockout);
    });

    test('pass on a failure without a reason', () async {
      await viewModel.loadBiometrics();
      fail(AppError.biometricFailed);
      expect(await unlockWithBiometrics(), isA<Error<bool>>());
      expect(viewModel.canUseBiometrics, isTrue);
    });

    test('ask for a missing Secret Key', () async {
      await viewModel.loadBiometrics();
      fakes.secretKeys.stored = null;
      expect(await unlockWithBiometrics(), done(false));
      expect(viewModel.needsSecretKey, isTrue);
      expect(viewModel.canUseBiometrics, isFalse);
    });
  });

  test('passes on a failure that no field can fix', () async {
    fakes.secretKeys.failNext['readSecretKey'] = const AppException(
      AppError.secureStoreFailed,
    );
    viewModel.setPassword('right');
    expect(await unlock(), isA<Error<bool>>());
    expect(viewModel.problem, isNull);
  });
}
