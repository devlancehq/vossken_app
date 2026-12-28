import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/sync/sync_status.dart';
import 'package:vossken_app/domain/models/vault/unlock_outcome.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/domain/use_cases/vault/vault_unlock_use_case.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/fakes/repositories/biometric_repository_fake.dart';
import '../../../../testing/fakes/repositories/secret_key_repository_fake.dart';
import '../../../../testing/fakes/repositories/session_repository_fake.dart';
import '../../../../testing/fakes/repositories/sync_repository_fake.dart';

Matcher _appError(AppError error) => isA<Error<Object?>>().having(
  (result) => result.error,
  'error',
  isA<AppException>().having((e) => e.error, 'error', error),
);

void main() {
  late List<String> log;
  late SessionRepositoryFake session;
  late SecretKeyRepositoryFake secretKeys;
  late BiometricRepositoryFake biometrics;
  late SyncRepositoryFake sync;
  late VaultUnlockUseCase useCase;

  Uint8List password([int last = 1]) => Uint8List.fromList([1, last]);

  setUp(() {
    log = [];
    session = SessionRepositoryFake(log: log)..state = VaultState.locked;
    secretKeys = SecretKeyRepositoryFake(log: log)..stored = [7];
    biometrics = BiometricRepositoryFake(log: log);
    sync = SyncRepositoryFake(session, log: log);
    useCase = VaultUnlockUseCase(
      sessionRepository: session,
      secretKeyRepository: secretKeys,
      biometricRepository: biometrics,
      syncRepository: sync,
    );
  });

  Matcher needsSecretKey(SecretKeyReason reason) =>
      isA<Ok<UnlockOutcome>>().having(
        (result) => result.value,
        'value',
        UnlockOutcome.needsSecretKey(reason),
      );

  test('unlocks with the stored key and zeroes every secret', () async {
    final typed = password();
    final result = await useCase.unlock(typed);
    expect((result as Ok<UnlockOutcome>).value, isA<Unlocked>());
    expect(session.unlockedWith, [7]);
    expect(log.last, 'recordPasswordUnlock');
    expect(typed, [0, 0]);
    expect(secretKeys.lastRead, [0]);
  });

  test('asks for a missing key', () async {
    secretKeys.stored = null;
    expect(
      await useCase.unlock(password()),
      needsSecretKey(SecretKeyReason.missing),
    );
  });

  test('asks for the key when the stored one cannot be read', () async {
    secretKeys.failNext['readSecretKey'] = const AppException(
      AppError.secretKeyUnusable,
    );
    expect(
      await useCase.unlock(password()),
      needsSecretKey(SecretKeyReason.unusable),
    );
  });

  test('asks for the key when the core refuses the stored one', () async {
    session.failNext['unlock'] = const VosskenException(
      VosskenError.invalidArgument,
      'Test',
    );
    expect(
      await useCase.unlock(password()),
      needsSecretKey(SecretKeyReason.unusable),
    );
  });

  test('stores a typed key after a good unlock only', () async {
    secretKeys.stored = null;
    await useCase.unlock(password(9), typedSecretKey: Uint8List(1));
    expect(secretKeys.stored, isNull);

    final typed = Uint8List.fromList([8]);
    await useCase.unlock(password(), typedSecretKey: typed);
    expect(secretKeys.stored, [8]);
    expect(typed, [0]);
  });

  test('locks again if a typed key cannot be stored', () async {
    secretKeys.failNext['saveSecretKey'] = const AppException(
      AppError.secureStoreFailed,
    );
    expect(
      await useCase.unlock(password(), typedSecretKey: Uint8List(1)),
      _appError(AppError.secureStoreFailed),
    );
    expect(session.state, VaultState.locked);
  });

  test('never asks the server unless it refused the login', () async {
    sync.status = const SyncStatus(on: true);
    expect(await useCase.unlock(password(9)), isA<Error<UnlockOutcome>>());
    expect(log, isNot(contains('relogin')));
    expect(session.state, VaultState.locked);
  });

  group('after the password changed on another device', () {
    setUp(() {
      sync.status = const SyncStatus(on: true, loginNeeded: true);
    });

    test('logs in with the new one and drops the biometric key', () async {
      final result = await useCase.unlock(password(9));
      final outcome = (result as Ok<UnlockOutcome>).value as Unlocked;
      expect(outcome.result.damagedIds, ['d1']);
      expect(biometrics.stored, isNull);
      expect(session.isUnlocked, isTrue);
    });

    test('still opens with the old one without the server', () async {
      expect(await useCase.unlock(password()), isA<Ok<UnlockOutcome>>());
      expect(log, isNot(contains('relogin')));
    });

    test('fails when the server refuses it', () async {
      sync.failNext['relogin'] = const VosskenException(
        VosskenError.wrongPassword,
        'Test',
      );
      expect(await useCase.unlock(password(9)), isA<Error<UnlockOutcome>>());
      expect(session.state, VaultState.locked);
      expect(biometrics.stored, isNotNull);
    });

    test('stays unlocked when only the login could not be stored', () async {
      sync
        ..unlocksOnFailure = true
        ..failNext['relogin'] = const AppException(
          AppError.syncLoginStoreFailed,
        );
      expect(await useCase.unlock(password(9)), isA<Ok<UnlockOutcome>>());
      expect(biometrics.stored, isNull);
    });
  });
}
