import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/key_file/key_file_repository_local.dart';
import 'package:vossken_app/data/services/file_service.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/item/field_value.dart';
import 'package:vossken_app/domain/models/item/key_encoding.dart';
import 'package:vossken_app/utils/result.dart';
import 'package:vossken_files/vossken_files.dart';

import '../../../../testing/fakes/transfer_fakes.dart';
import '../../../../testing/fakes/vault_path_service_fake.dart';

void main() {
  late Directory root;
  late TestFiles files;
  late KeyFileRepositoryLocal repository;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('vossken_key_file');
    files = TestFiles();
    repository = KeyFileRepositoryLocal(
      files: files,
      fileService: const FileService(),
      vaultPathService: VaultPathServiceFake(root.path),
    );
  });

  tearDown(() async {
    final folder = Directory(
      '${root.path}/cache/${KeyFileRepositoryLocal.folder}',
    );
    expect(folder.existsSync(), isFalse);
    await root.delete(recursive: true);
  });

  Matcher appError(AppError error) => isA<Error<KeyValue?>>().having(
    (result) => result.error,
    'error',
    isA<AppException>().having((e) => e.error, 'error', error),
  );

  Future<KeyValue?> pick() async =>
      (await repository.pick() as Ok<KeyValue?>).value;

  test('returns text as it is', () async {
    files
      ..picked = utf8.encode('line 1\nline 2\n')
      ..pickedName = 'id_ed25519';
    final key = await pick();
    expect(
      key,
      const FieldValue.key(value: 'line 1\nline 2\n', fileName: 'id_ed25519'),
    );
    expect(key!.size, 14);
  });

  for (final (name, bytes) in [
    ('not UTF-8', [0xff, 0xfe]),
    ('zeros', [0x61, 0x00]),
  ]) {
    test('returns a file with $name as Base64', () async {
      files.picked = bytes;
      final key = await pick();
      expect(key!.encoding, KeyEncoding.base64);
      expect(base64.decode(key.value), bytes);
      expect(key.size, 2);
    });
  }

  test('saves a key with the bytes of its file', () async {
    Future<bool> save(KeyValue key) async =>
        (await repository.save(key) as Ok<bool>).value;

    expect(
      await save(
        const KeyValue(value: 'line 1\nline 2\n', fileName: 'a/id_ed25519'),
      ),
      isTrue,
    );
    expect(
      await save(
        KeyValue(
          value: base64.encode([0xff, 0x00]),
          encoding: KeyEncoding.base64,
        ),
      ),
      isTrue,
    );
    expect(files.savedNames, ['a_id_ed25519', 'key']);
    expect(files.savedBytes, [
      utf8.encode('line 1\nline 2\n'),
      [0xff, 0x00],
    ]);
  });

  test('tells when a key was not saved', () async {
    const key = KeyValue(value: 'key', fileName: 'key');
    files.saves = false;
    expect((await repository.save(key) as Ok<bool>).value, isFalse);
    files.fails = FilesErrorCode.failed;
    expect(
      await repository.save(key),
      isA<Error<bool>>().having(
        (result) => result.error,
        'error',
        isA<AppException>().having(
          (e) => e.error,
          'error',
          AppError.fileFailed,
        ),
      ),
    );
  });

  test('makes file names safe', () {
    String safe(String name) => KeyFileRepositoryLocal.safeFileName(name);
    expect(safe('my key (1).pem'), 'my key (1).pem');
    expect(safe('a/b\\c\nd'), 'a_b_c_d');
    expect(safe('..'), 'key');
    expect(safe(' '), 'key');
    expect(utf8.encode(safe('é' * 200)), hasLength(254));
  });

  test('returns null when the user cancels', () async {
    files.picked = null;
    expect(await pick(), isNull);
  });

  test('refuses an empty file', () async {
    files.picked = [];
    expect(await repository.pick(), appError(AppError.fileEmpty));
  });

  test('refuses a file that is too large once it is Base64', () async {
    files.picked = List.filled(50 * 1024, 0xff);
    expect(await repository.pick(), appError(AppError.fileTooLarge));
  });

  test('deletes what a killed app left behind', () async {
    await File(
      '${root.path}/cache/${KeyFileRepositoryLocal.folder}/key',
    ).create(recursive: true);
    expect(await repository.deleteLeftovers(), isA<Ok<void>>());
  });

  test('reports a failed picker', () async {
    files.fails = FilesErrorCode.tooLarge;
    expect(await repository.pick(), appError(AppError.fileTooLarge));
  });
}
