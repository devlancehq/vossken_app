import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_files/src/messages.g.dart';
import 'package:vossken_files/vossken_files.dart';

class _Api extends Fake implements FilesHostApi {
  PickedFileMessage? picked;
  PickedCopyMessage? copied;
  String? error;

  @override
  Future<PickedCopyMessage?> pickCopy(String directory, int maxBytes) async =>
      copied;

  @override
  Future<PickedFileMessage?> pickInPlace() async =>
      error == null ? picked : throw PlatformException(code: error!);
}

void main() {
  late _Api api;
  late VosskenFiles files;

  setUp(() {
    api = _Api();
    files = VosskenFiles(api: api);
  });

  test('returns the picked file', () async {
    api.picked = PickedFileMessage(
      handle: 'h',
      name: 'export.csv',
      canDelete: true,
    );
    final file = await files.pickInPlace();
    expect(file!.handle, 'h');
    expect(file.name, 'export.csv');
    expect(file.canDelete, isTrue);
  });

  test('returns the copy with the name of the picked file', () async {
    Future<PickedCopy?> pick() =>
        files.pickCopy(destinationDirectory: '/tmp', maxBytes: 1);
    expect(await pick(), isNull);
    api.copied = PickedCopyMessage(path: '/tmp/copy', name: 'id_ed25519');
    final copy = await pick();
    expect(copy!.path, '/tmp/copy');
    expect(copy.name, 'id_ed25519');
  });

  test('returns null when the user cancels', () async {
    expect(await files.pickInPlace(), isNull);
  });

  for (final (code, expected) in [
    ('busy', FilesErrorCode.busy),
    ('tooLarge', FilesErrorCode.tooLarge),
    ('channel-error', FilesErrorCode.failed),
  ]) {
    test('maps $code to $expected', () async {
      api.error = code;
      await expectLater(
        files.pickInPlace(),
        throwsA(isA<FilesException>().having((e) => e.code, 'code', expected)),
      );
    });
  }
}
