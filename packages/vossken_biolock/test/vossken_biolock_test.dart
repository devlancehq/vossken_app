import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_biolock/src/messages.g.dart';
import 'package:vossken_biolock/vossken_biolock.dart';

class _Api extends Fake implements BiolockHostApi {
  Uint8List? stored;
  String? error;

  void _check() {
    if (error != null) throw PlatformException(code: error!);
  }

  @override
  Future<SupportMessage> support() async {
    _check();
    return SupportMessage(
      availability: AvailabilityMessage.available,
      kind: KindMessage.touchId,
    );
  }

  @override
  Future<void> enable(
    String account,
    Uint8List secret,
    String binding,
    PromptMessage prompt,
  ) async {
    _check();
    stored = Uint8List.fromList(secret);
  }

  @override
  Future<Uint8List> unlock(
    String account,
    String binding,
    PromptMessage prompt,
  ) async {
    _check();
    return stored!.asUnmodifiableView();
  }
}

const _prompt = BiolockPrompt(
  title: 'Unlock',
  subtitle: '',
  reason: 'unlock',
  cancel: 'Cancel',
);

void main() {
  late _Api api;
  late VosskenBiolock biolock;

  setUp(() {
    api = _Api();
    biolock = VosskenBiolock(api: api);
  });

  test('reports what the device offers', () async {
    final support = await biolock.support();
    expect(support.availability, BiometricAvailability.available);
    expect(support.kind, BiometricKind.touchId);
  });

  test('offers nothing when the platform fails', () async {
    api.error = 'unknown';
    expect(await biolock.support(), BiometricSupport.none);
  });

  test('zeroes the secret and returns a writable copy', () async {
    final secret = Uint8List.fromList([1, 2, 3]);
    await biolock.enable('vault', secret, 'binding', _prompt);
    expect(secret, [0, 0, 0]);

    final opened = await biolock.unlock('vault', 'binding', _prompt);
    expect(opened, [1, 2, 3]);
    opened.fillRange(0, opened.length, 0);
  });

  test('zeroes the secret when enabling fails', () async {
    api.error = 'cancelled';
    final secret = Uint8List.fromList([1, 2, 3]);
    await expectLater(
      biolock.enable('vault', secret, 'binding', _prompt),
      throwsA(
        isA<BiolockException>().having(
          (e) => e.code,
          'code',
          BiolockErrorCode.cancelled,
        ),
      ),
    );
    expect(secret, [0, 0, 0]);
  });
}
