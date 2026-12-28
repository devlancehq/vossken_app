import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_keystore/src/messages.g.dart';
import 'package:vossken_keystore/vossken_keystore.dart';

class _Api extends Fake implements KeystoreHostApi {
  final items = <String, Uint8List>{};
  String? error;

  void _check() {
    if (error != null) throw PlatformException(code: error!);
  }

  @override
  Future<void> save(String account, Uint8List secret) async {
    _check();
    items[account] = Uint8List.fromList(secret);
  }

  @override
  Future<Uint8List?> read(String account) async {
    _check();
    return items[account]?.asUnmodifiableView();
  }
}

void main() {
  late _Api api;
  late VosskenKeystore keystore;

  setUp(() {
    api = _Api();
    keystore = VosskenKeystore(api: api);
  });

  test('saves a secret and zeroes the buffer', () async {
    final secret = Uint8List.fromList([1, 2, 3]);
    await keystore.save('vault', secret);
    expect(api.items['vault'], [1, 2, 3]);
    expect(secret, [0, 0, 0]);
  });

  test('zeroes the buffer when saving fails', () async {
    api.error = 'unavailable';
    final secret = Uint8List.fromList([1, 2, 3]);
    await expectLater(
      keystore.save('vault', secret),
      throwsA(isA<KeystoreException>()),
    );
    expect(secret, [0, 0, 0]);
  });

  test('returns a copy the caller can zero', () async {
    api.items['vault'] = Uint8List.fromList([1, 2, 3]);
    final secret = await keystore.read('vault');
    expect(secret, [1, 2, 3]);
    secret!.fillRange(0, secret.length, 0);
  });

  test('returns null when nothing is stored', () async {
    expect(await keystore.read('vault'), isNull);
  });

  for (final (code, expected) in [
    ('keyUnusable', KeystoreErrorCode.keyUnusable),
    ('channel-error', KeystoreErrorCode.unknown),
  ]) {
    test('maps $code to $expected', () async {
      api.error = code;
      await expectLater(
        keystore.read('vault'),
        throwsA(
          isA<KeystoreException>().having((e) => e.code, 'code', expected),
        ),
      );
    });
  }
}
