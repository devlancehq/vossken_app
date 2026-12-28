import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/services/file_service.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/utils/result.dart';

void main() {
  const files = FileService();
  late Directory directory;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('file_service');
    addTearDown(() => directory.deleteSync(recursive: true));
  });

  Iterable<String> names() =>
      directory.listSync().map((entry) => entry.path.split('/').last);

  test('an atomic write can be read back and leaves no other file', () async {
    final path = '${directory.path}/a.json';
    await files.writeStringAtomic(path, 'old');
    expect(await files.writeStringAtomic(path, 'new'), isA<Ok<void>>());

    expect(names(), ['a.json']);
    expect(await files.readString(path, maxBytes: 3), _ok('new'));
  });

  test('a failed atomic write keeps the target and leaves no file', () async {
    final path = '${directory.path}/target';
    Directory('$path/full').createSync(recursive: true);

    expect(
      await files.writeStringAtomic(path, 'x'),
      _error(AppError.storageUnavailable),
    );
    expect(names(), ['target']);
  });

  test('a missing text file is null, missing bytes are an error', () async {
    final path = '${directory.path}/none';
    expect(await files.readString(path, maxBytes: 9), _ok(null));
    expect(
      await files.readBytes(path, maxBytes: 9),
      _error(AppError.storageUnavailable),
    );
  });

  test('files above the limit are refused', () async {
    final path = '${directory.path}/a';
    expect(await files.writeBytes(path, [1, 2, 3]), isA<Ok<void>>());

    expect(
      await files.readBytes(path, maxBytes: 3),
      _ok(Uint8List.fromList([1, 2, 3])),
    );
    expect(
      await files.readBytes(path, maxBytes: 2),
      _error(AppError.fileTooLarge),
    );
    expect(
      await files.readString(path, maxBytes: 2),
      _error(AppError.fileTooLarge),
    );
  });

  test('text that is not UTF-8 is an error', () async {
    final path = '${directory.path}/a';
    await files.writeBytes(path, [0xff, 0xfe]);
    expect(
      await files.readString(path, maxBytes: 9),
      _error(AppError.storageUnavailable),
    );
  });

  test('writing into a missing folder is an error', () async {
    expect(
      await files.writeBytes('${directory.path}/none/a', [1]),
      _error(AppError.storageUnavailable),
    );
  });

  test('creates and deletes, and a missing target is fine', () async {
    final folder = '${directory.path}/x/y';
    expect(await files.createDirectory(folder), isA<Ok<void>>());
    File('$folder/a').writeAsStringSync('1');
    expect(await files.exists('$folder/a'), _ok(true));

    expect(await files.deleteFile('$folder/a'), isA<Ok<void>>());
    expect(await files.deleteFile('$folder/a'), isA<Ok<void>>());
    expect(await files.exists('$folder/a'), _ok(false));

    File('$folder/b').writeAsStringSync('1');
    expect(
      await files.deleteDirectory('${directory.path}/x'),
      isA<Ok<void>>(),
    );
    expect(
      await files.deleteDirectory('${directory.path}/x'),
      isA<Ok<void>>(),
    );
    expect(names(), isEmpty);
  });
}

Matcher _ok(Object? value) =>
    isA<Ok<Object?>>().having((ok) => ok.value, 'value', value);

Matcher _error(AppError error) => isA<Error<Object?>>().having(
  (result) => (result.error as AppException).error,
  'error',
  error,
);
