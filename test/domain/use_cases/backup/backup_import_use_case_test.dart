import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/backup/import_mode.dart';
import 'package:vossken_app/domain/use_cases/backup/backup_import_use_case.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/fakes/repositories/backup_repository_fake.dart';
import '../../../../testing/fakes/repositories/secret_key_repository_fake.dart';
import '../../../../testing/fakes/repositories/session_repository_fake.dart';

Matcher _appError(AppError error) => isA<Error<Object?>>().having(
  (result) => result.error,
  'error',
  isA<AppException>().having((e) => e.error, 'error', error),
);

void main() {
  late BackupRepositoryFake backups;
  late SecretKeyRepositoryFake secretKeys;
  late Uint8List password;

  Future<Result<Object?>> import({Uint8List? secretKey}) =>
      BackupImportUseCase(
        backupRepository: backups,
        secretKeyRepository: secretKeys,
      ).import(
        'backup',
        password,
        mode: ImportMode.merge,
        secretKey: secretKey,
      );

  setUp(() {
    backups = BackupRepositoryFake(SessionRepositoryFake());
    secretKeys = SecretKeyRepositoryFake()..stored = [7];
    password = Uint8List.fromList([1]);
  });
  tearDown(() => expect(password, [0]));

  test("uses this device's key without another one", () async {
    expect(await import(), isA<Ok<Object?>>());
    expect(backups.importedWith, [7]);
  });

  test("uses the backup's own key", () async {
    await import(secretKey: Uint8List.fromList([8]));
    expect(backups.importedWith, [8]);
    expect(secretKeys.log, isEmpty);
  });

  test('imports nothing without a key', () async {
    secretKeys.stored = null;
    expect(await import(), _appError(AppError.secretKeyMissing));
    secretKeys.failNext['readSecretKey'] = const AppException(
      AppError.secureStoreFailed,
    );
    expect(await import(), _appError(AppError.secureStoreFailed));
    expect(backups.log, isEmpty);
  });
}
