import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/biometric/biometric_gate.dart';
import 'package:vossken_app/domain/models/biometric/biometric_prompt.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/domain/use_cases/biometric/biometric_enable_use_case.dart';
import 'package:vossken_app/domain/use_cases/biometric/biometric_unlock_use_case.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/fakes/repositories/biometric_repository_fake.dart';
import '../../../../testing/fakes/repositories/secret_key_repository_fake.dart';
import '../../../../testing/fakes/repositories/session_repository_fake.dart';

const _prompt = BiometricPrompt(
  title: 'Unlock',
  subtitle: '',
  reason: 'unlock',
  cancel: 'Cancel',
);
const _wrongPassword = VosskenException(VosskenError.wrongPassword, 'Test');

Matcher _appError(AppError error) => isA<Error<Object?>>().having(
  (result) => result.error,
  'error',
  isA<AppException>().having((e) => e.error, 'error', error),
);

void main() {
  late SessionRepositoryFake session;
  late SecretKeyRepositoryFake secretKeys;
  late BiometricRepositoryFake biometrics;

  setUp(() {
    session = SessionRepositoryFake()..state = VaultState.locked;
    secretKeys = SecretKeyRepositoryFake()..stored = [7];
    biometrics = BiometricRepositoryFake();
  });

  group('enable', () {
    late Uint8List password;
    Future<Result<void>> enable() => BiometricEnableUseCase(
      sessionRepository: session,
      biometricRepository: biometrics,
    ).enable(password, _prompt);

    setUp(() {
      password = Uint8List.fromList([1]);
      biometrics.stored = null;
    });
    tearDown(() => expect(password, [0]));

    test('stores the key', () async {
      expect(await enable(), isA<Ok<void>>());
      expect(biometrics.stored, [5, 5]);
    });

    test('stores nothing with a wrong password', () async {
      session.failNext['biometricKey'] = _wrongPassword;
      expect(await enable(), isA<Error<void>>());
      expect(biometrics.log, isEmpty);
    });

    test('stops without a binding', () async {
      session.failNext['biometricBinding'] = _wrongPassword;
      expect(await enable(), isA<Error<void>>());
      expect(biometrics.log, isEmpty);
    });
  });

  group('unlock', () {
    Future<Result<Object?>> unlock() => BiometricUnlockUseCase(
      sessionRepository: session,
      secretKeyRepository: secretKeys,
      biometricRepository: biometrics,
    ).unlock(_prompt);

    test('opens the vault', () async {
      expect(await unlock(), isA<Ok<Object?>>());
      expect(session.isUnlocked, isTrue);
      expect(secretKeys.lastRead, [0]);
    });

    test('shows no prompt while the password is needed', () async {
      biometrics.gateValue = const BiometricGate.passwordRequired(
        BiometricReason.restart,
      );
      expect(await unlock(), _appError(AppError.biometricUnavailable));
      expect(biometrics.log, isEmpty);
    });

    test('shows no prompt without a Secret Key', () async {
      secretKeys.stored = null;
      expect(await unlock(), _appError(AppError.secretKeyMissing));
      expect(biometrics.log, isEmpty);
    });

    test('zeroes the Secret Key when the prompt is closed', () async {
      biometrics.failNext['biometricPrompt'] = const AppException(
        AppError.biometricCancelled,
      );
      expect(await unlock(), _appError(AppError.biometricCancelled));
      expect(secretKeys.lastRead, [0]);
    });

    test('drops a key the vault no longer accepts', () async {
      session.failNext['unlockWithMasterKey'] = _wrongPassword;
      expect(await unlock(), _appError(AppError.biometricChanged));
      expect(biometrics.stored, isNull);
    });
  });
}
