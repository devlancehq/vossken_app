import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_shield/src/messages.g.dart';
import 'package:vossken_shield/vossken_shield.dart';

class _Api extends Fake implements ShieldHostApi {
  Uint8List? copied;
  int? expirySeconds;
  bool fails = false;

  @override
  Future<void> copySensitive(Uint8List value, int? expirySeconds) async {
    if (fails) throw PlatformException(code: 'failed');
    this.expirySeconds = expirySeconds;
    copied = Uint8List.fromList(value);
  }
}

/// Sends [message] to the event handler named [method].
Future<void> _send(String method, List<Object?>? message) =>
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(
          'dev.flutter.pigeon.vossken_shield.ShieldFlutterApi.$method',
          ShieldFlutterApi.pigeonChannelCodec.encodeMessage(message),
          (_) {},
        );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('copies a value and zeroes the buffer', () async {
    final api = _Api();
    final value = Uint8List.fromList([1, 2]);
    await VosskenShield(api: api).copySensitive(value);
    expect(api.copied, [1, 2]);
    expect(value, [0, 0]);
  });

  test('passes the expiry on in seconds', () async {
    final api = _Api();
    final shield = VosskenShield(api: api);
    await shield.copySensitive(
      Uint8List.fromList([1]),
      expiry: const Duration(minutes: 1),
    );
    expect(api.expirySeconds, 60);
    await shield.copySensitive(Uint8List.fromList([1]));
    expect(api.expirySeconds, isNull);
  });

  test('zeroes the buffer when copying fails', () async {
    final value = Uint8List.fromList([1, 2]);
    await expectLater(
      VosskenShield(api: _Api()..fails = true).copySensitive(value),
      throwsA(isA<ShieldException>()),
    );
    expect(value, [0, 0]);
  });

  test('reports device locks and screen capture', () async {
    final shield = VosskenShield(api: _Api());
    final locks = <void>[];
    final captures = <bool>[];
    final subscriptions = [
      shield.systemLocks.listen(locks.add),
      shield.screenCaptureChanges.listen(captures.add),
    ];
    addTearDown(() async {
      for (final subscription in subscriptions) {
        await subscription.cancel();
      }
    });

    await _send('onSystemLocked', null);
    await _send('onScreenCaptureChanged', [true]);
    await pumpEventQueue();

    expect(locks, hasLength(1));
    expect(captures, [true]);
  });
}
