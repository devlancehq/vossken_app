import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_credentials/src/messages.g.dart';
import 'package:vossken_credentials/vossken_credentials.dart';

class _Api extends Fake implements CredentialsHostApi {
  bool fails = false;
  bool opened = false;
  String errorCode = 'unavailable';
  ReceivedMessage? received;

  void _check() {
    if (fails) throw PlatformException(code: errorCode);
  }

  @override
  Future<StatusMessage> status() async {
    _check();
    return StatusMessage(
      supported: true,
      passwordsEnabled: true,
      passkeysEnabled: false,
      passkeysSupported: true,
      outdatedSystem: '13',
    );
  }

  @override
  Future<void> openSystemSettings() async {
    _check();
    opened = true;
  }

  Uint8List? accounts;

  @override
  Future<void> shareAccounts(Uint8List accounts) async {
    _check();
    this.accounts = accounts;
  }

  @override
  Future<void> forgetAccounts() async {
    _check();
    accounts = null;
  }

  @override
  Future<bool> canReceive() async {
    _check();
    return true;
  }

  @override
  Future<String> systemVersion() async {
    _check();
    return '18.6';
  }

  @override
  Future<bool> hasOffer() async {
    _check();
    return true;
  }

  @override
  Future<ReceivedMessage?> receive() async {
    _check();
    return received;
  }
}

void main() {
  late _Api api;
  late VosskenCredentials credentials;

  setUp(() {
    api = _Api();
    credentials = VosskenCredentials(api: api);
  });

  test('returns the status', () async {
    final status = await credentials.status();
    expect(status.supported, isTrue);
    expect(status.passwordsEnabled, isTrue);
    expect(status.passkeysEnabled, isFalse);
    expect(status.passkeysSupported, isTrue);
    expect(status.outdatedSystem, '13');
  });

  test('is unsupported when the platform fails', () async {
    api.fails = true;
    expect(await credentials.status(), CredentialsStatus.unsupported);
  });

  test('is unsupported without a platform implementation', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    expect(await VosskenCredentials().status(), CredentialsStatus.unsupported);
  });

  test('opens the system settings', () async {
    await credentials.openSystemSettings();
    expect(api.opened, isTrue);
  });

  test('reports settings that did not open', () async {
    api.fails = true;
    await expectLater(
      credentials.openSystemSettings(),
      throwsA(isA<CredentialsException>()),
    );
  });

  test('shares and forgets accounts, or says that it did not', () async {
    await credentials.shareAccounts(Uint8List.fromList([1]));
    expect(api.accounts, [1]);
    await credentials.forgetAccounts();
    expect(api.accounts, isNull);
    api.fails = true;
    final fails = throwsA(isA<CredentialsException>());
    await expectLater(credentials.shareAccounts(Uint8List(0)), fails);
    await expectLater(credentials.forgetAccounts(), fails);
  });

  test('tells whether other apps can send their passwords', () async {
    expect(await credentials.canReceive(), isTrue);
    expect(await credentials.systemVersion(), '18.6');
    expect(await credentials.hasOffer(), isTrue);
    api.fails = true;
    expect(await credentials.canReceive(), isFalse);
    expect(await credentials.systemVersion(), isEmpty);
    expect(await credentials.hasOffer(), isFalse);
  });

  test('receives what another app sends', () async {
    expect(await credentials.receive(), isNull);
    api.received = ReceivedMessage(
      data: Uint8List.fromList([1, 2]).asUnmodifiableView(),
      sender: 'Other',
    );
    final received = await credentials.receive();
    expect(received?.data, [1, 2]);
    expect(received?.sender, 'Other');
    // Has to be possible, so that it can be wiped.
    received?.data.fillRange(0, 2, 0);
  });

  test('says why nothing was received', () async {
    api.fails = true;
    Matcher fails({required bool noSender}) => throwsA(
      isA<ReceiveException>().having((e) => e.noSender, 'noSender', noSender),
    );
    await expectLater(credentials.receive(), fails(noSender: false));
    api.errorCode = 'noSender';
    await expectLater(credentials.receive(), fails(noSender: true));
  });

  test('passes on offers', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    var offers = 0;
    final subscription = credentials.offers.listen((_) => offers++);
    addTearDown(subscription.cancel);
    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(
          'dev.flutter.pigeon.vossken_credentials.CredentialsFlutterApi.offered',
          CredentialsFlutterApi.pigeonChannelCodec.encodeMessage(null),
          (_) {},
        );
    await Future<void>.delayed(Duration.zero);
    expect(offers, 1);
  });
}
