import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_scan/src/messages.g.dart';
import 'package:vossken_scan/vossken_scan.dart';

class _Api extends Fake implements ScanHostApi {
  String? text;
  String? error;

  @override
  Future<String?> scan(ScanTextsMessage texts) async =>
      error == null ? text : throw PlatformException(code: error!);

  List<String>? found;

  @override
  Future<List<String>?> scanScreen() async =>
      error == null ? found : throw PlatformException(code: error!);

  @override
  Future<List<String>?> scanImage() => scanScreen();
}

const _texts = ScanTexts(
  title: 'Title',
  hint: 'hint',
  details: 'details',
  close: 'Close',
  instead: 'Instead',
  torch: 'Light',
  hidden: 'Hidden',
);

Matcher _throws(ScanErrorCode code) =>
    throwsA(isA<ScanException>().having((e) => e.code, 'code', code));

void main() {
  late _Api api;
  late VosskenScan scan;

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    api = _Api();
    scan = VosskenScan(api: api);
  });
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('returns the decoded text', () async {
    api.text = 'otpauth://totp/x';
    expect(await scan.scan(_texts), 'otpauth://totp/x');
  });

  test('refuses text over the limit, counted in bytes', () async {
    api.text = 'é' * (maxScanBytes ~/ 2);
    expect(await scan.scan(_texts), api.text);
    api.text = '${api.text}x';
    await expectLater(scan.scan(_texts), _throws(ScanErrorCode.tooLarge));
  });

  test('maps a refused permission', () async {
    api.error = 'denied';
    await expectLater(scan.scan(_texts), _throws(ScanErrorCode.denied));
  });

  group('macOS', () {
    setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.macOS);

    test('has no camera scanner', () async {
      expect(scan.isSupported, isFalse);
      await expectLater(scan.scan(_texts), _throws(ScanErrorCode.unavailable));
    });

    test('returns what is in a picture, without long texts', () async {
      expect(await scan.scanScreen(), isNull);
      api.found = [];
      expect(await scan.scanImage(), isEmpty);
      final long = 'x' * (maxScanBytes + 1);
      api.found = [long, 'a', 'b'];
      expect(await scan.scanScreen(), ['a', 'b']);
      api.found = [long];
      await expectLater(scan.scanImage(), _throws(ScanErrorCode.tooLarge));
    });

    test('says when the screen needs a newer version', () async {
      api.error = 'screenUnavailable';
      await expectLater(
        scan.scanScreen(),
        _throws(ScanErrorCode.screenUnavailable),
      );
    });
  });

  test('pictures are only scanned on macOS', () async {
    await expectLater(scan.scanScreen(), _throws(ScanErrorCode.unavailable));
    await expectLater(scan.scanImage(), _throws(ScanErrorCode.unavailable));
  });
}
