import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/secret_key/secret_key_repository_local.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/utils/result.dart';
import 'package:vossken_keystore/vossken_keystore.dart';

import '../../../../testing/fakes/vossken_keystore_fake.dart';

void main() {
  late VosskenKeystoreFake keystore;
  late SecretKeyRepositoryLocal repository;

  setUp(() {
    keystore = VosskenKeystoreFake();
    repository = SecretKeyRepositoryLocal(keystore: keystore);
  });

  test('saves, reads and deletes, and zeroes what it saved', () async {
    final key = utf8.encode('V1-TEST');
    expect(await repository.save(key), isA<Ok<void>>());
    expect(key, everyElement(0));
    expect(await repository.read(), _ok(utf8.encode('V1-TEST')));

    expect(await repository.delete(), isA<Ok<void>>());
    expect(await repository.read(), _ok(null));
  });

  test('only a stored key that can not be opened is unusable', () async {
    for (final code in KeystoreErrorCode.values) {
      keystore.error = code;
      final error = switch (code) {
        KeystoreErrorCode.keyUnusable ||
        KeystoreErrorCode.corrupted => AppError.secretKeyUnusable,
        _ => AppError.secureStoreFailed,
      };
      expect(await repository.read(), _error(error), reason: code.name);
      expect(await repository.delete(), _error(error), reason: code.name);
      final key = utf8.encode('V1-TEST');
      expect(await repository.save(key), _error(error), reason: code.name);
      expect(key, everyElement(0));
    }
  });

  test('clears what an earlier install left and marks this one', () async {
    keystore.stored['other'] = utf8.encode('x');
    expect(await repository.isInstallMarked(), _ok(false));
    expect(await repository.clearLeftovers(), isA<Ok<void>>());
    expect(keystore.stored, isEmpty);
    expect(await repository.markInstall(), isA<Ok<void>>());
    expect(await repository.isInstallMarked(), _ok(true));
  });

  test('every failure around leftovers is the same error', () async {
    for (final code in KeystoreErrorCode.values) {
      keystore.error = code;
      final error = _error(AppError.leftoverKeysNotCleared);
      expect(await repository.isInstallMarked(), error);
      expect(await repository.clearLeftovers(), error);
      expect(await repository.markInstall(), error);
    }
  });
}

Matcher _ok(Object? value) =>
    isA<Ok<Object?>>().having((ok) => ok.value, 'value', value);

Matcher _error(AppError error) => isA<Error<Object?>>().having(
  (result) => (result.error as AppException).error,
  'error',
  error,
);
