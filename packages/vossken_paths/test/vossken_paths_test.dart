import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_paths/src/messages.g.dart';
import 'package:vossken_paths/vossken_paths.dart';

class _Api extends Fake implements PathsHostApi {
  String? error;

  @override
  Future<String> vaultDirectory() async =>
      error == null ? '/vault' : throw PlatformException(code: error!);
}

void main() {
  final api = _Api();
  final paths = VosskenPaths(api: api);

  test('returns the vault directory', () async {
    expect(await paths.vaultDirectory(), '/vault');
  });

  for (final (code, expected) in [
    ('appGroupNotConfigured', VaultPathErrorCode.appGroupNotConfigured),
    ('failed', VaultPathErrorCode.failed),
    ('channel-error', VaultPathErrorCode.failed),
  ]) {
    test('maps $code to $expected', () async {
      api.error = code;
      await expectLater(
        paths.vaultDirectory(),
        throwsA(
          isA<VaultPathException>().having((e) => e.code, 'code', expected),
        ),
      );
    });
  }
}
