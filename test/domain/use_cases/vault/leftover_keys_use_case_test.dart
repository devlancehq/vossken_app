import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/domain/use_cases/vault/leftover_keys_use_case.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/fakes/repositories/secret_key_repository_fake.dart';
import '../../../../testing/fakes/repositories/session_repository_fake.dart';

void main() {
  late SessionRepositoryFake session;
  late SecretKeyRepositoryFake secretKeys;
  late LeftoverKeysUseCase useCase;

  setUp(() {
    session = SessionRepositoryFake();
    secretKeys = SecretKeyRepositoryFake()..stored = [1];
    useCase = LeftoverKeysUseCase(
      sessionRepository: session,
      secretKeyRepository: secretKeys,
    );
  });

  test('clears old keys once on a new install', () async {
    expect(await useCase.clearOnFirstStart(), isA<Ok<void>>());
    expect(secretKeys.stored, isNull);
    expect(secretKeys.isMarked, isTrue);

    secretKeys.stored = [2];
    await useCase.clearOnFirstStart();
    expect(secretKeys.stored, [2]);
  });

  test('never clears while there is a vault', () async {
    session.state = VaultState.locked;
    await useCase.clear();
    await useCase.clearOnFirstStart();
    expect(secretKeys.stored, [1]);
    expect(secretKeys.isMarked, isTrue);
  });

  test('never clears when the vault file cannot be checked', () async {
    session.failNext['vaultExists'] = const AppException(
      AppError.storageUnavailable,
    );
    expect(await useCase.clearOnFirstStart(), isA<Error<void>>());
    expect(secretKeys.stored, [1]);
    expect(secretKeys.isMarked, isFalse);
  });

  test('tries again at the next start if clearing failed', () async {
    secretKeys.failNext['clearLeftovers'] = const AppException(
      AppError.leftoverKeysNotCleared,
    );
    expect(await useCase.clearOnFirstStart(), isA<Error<void>>());
    expect(secretKeys.isMarked, isFalse);
  });
}
