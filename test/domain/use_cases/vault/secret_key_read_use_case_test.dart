import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/domain/use_cases/vault/secret_key_read_use_case.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/fakes/repositories/secret_key_repository_fake.dart';
import '../../../../testing/fakes/repositories/session_repository_fake.dart';

Matcher _appError(AppError error) => isA<Error<Object?>>().having(
  (result) => result.error,
  'error',
  isA<AppException>().having((e) => e.error, 'error', error),
);

void main() {
  late SessionRepositoryFake session;
  late SecretKeyRepositoryFake secretKeys;
  late SecretKeyReadUseCase useCase;

  setUp(() {
    session = SessionRepositoryFake()..state = VaultState.unlocked;
    secretKeys = SecretKeyRepositoryFake()..stored = utf8.encode('V1');
    useCase = SecretKeyReadUseCase(
      sessionRepository: session,
      secretKeyRepository: secretKeys,
    );
  });

  test('returns the key and zeroes the buffer', () async {
    expect((await useCase.read() as Ok<String>).value, 'V1');
    expect(secretKeys.lastRead, [0, 0]);
  });

  test('refuses while the vault is locked', () async {
    session.state = VaultState.locked;
    expect(
      (await useCase.read() as Error<String>).error,
      isA<VosskenException>().having(
        (e) => e.error,
        'error',
        VosskenError.locked,
      ),
    );
    expect(secretKeys.log, isEmpty);
  });

  test('reports a missing or damaged key', () async {
    secretKeys.stored = null;
    expect(await useCase.read(), _appError(AppError.secretKeyMissing));
    secretKeys.stored = [0xff];
    expect(await useCase.read(), _appError(AppError.secretKeyUnusable));
  });

  test('checks the master password first and zeroes it', () async {
    final password = utf8.encode('password');
    expect(await useCase.readWithPassword(password), isA<Ok<String>>());
    expect(password, everyElement(0));

    secretKeys.log.clear();
    session.failNext['verifyPassword'] = const VosskenException(
      VosskenError.wrongPassword,
      'Test',
    );
    expect(
      await useCase.readWithPassword(utf8.encode('wrong')),
      isA<Error<String>>(),
    );
    expect(secretKeys.log, isEmpty);
  });
}
