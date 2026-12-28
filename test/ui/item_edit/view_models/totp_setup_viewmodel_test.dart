import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/item/field_part_name.dart';
import 'package:vossken_app/domain/models/item/field_value.dart';
import 'package:vossken_app/domain/models/item/totp_algorithm.dart';
import 'package:vossken_app/domain/models/scan/scan_prompt.dart';
import 'package:vossken_app/ui/item_edit/view_models/totp_setup_viewmodel.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';

void main() {
  const key = 'JBSW Y3DP EHPK 3PXP';
  const link = 'otpauth://totp/GitHub:alice?secret=JBSWY3DPEHPK3PXP&period=60';
  const prompt = ScanPrompt(
    title: '',
    hint: '',
    details: '',
    close: '',
    instead: '',
    torch: '',
    hidden: '',
  );
  late AppFakes fakes;

  setUp(() => fakes = AppFakes());

  /// Dispose it in the test: its timer runs as long as the form is open.
  TotpSetupViewModel open([FieldValue? initial]) => TotpSetupViewModel(
    itemRepository: fakes.items,
    scanQrUseCase: fakes.scanQr,
    clipboardRepository: fakes.clipboard,
    initial: initial,
  );

  testWidgets('shows the code of a typed key', (tester) async {
    final totp = open();
    await tester.pump();
    expect(totp.code, isNull);
    expect(totp.isComplete, isFalse);

    totp.setKey(' $key ');
    // Not checked yet.
    expect(totp.isComplete, isFalse);
    await tester.pump();
    expect(totp.code, '481093');
    expect(totp.isComplete, isTrue);
    expect(totp.period, 30);
    expect(totp.value, const FieldValue.totp(secret: key));
    totp.dispose();
  });

  testWidgets('says that a key is wrong only after a moment', (tester) async {
    final totp = open()..setKey('JBS');
    await tester.pump();
    expect(totp.showsWrongKey, isFalse);
    await tester.pump(TotpSetupViewModel.patience);
    expect(totp.showsWrongKey, isTrue);

    totp.setKey('JB');
    await tester.pump();
    expect(totp.showsWrongKey, isFalse);
    totp.showWrongKey();
    expect(totp.showsWrongKey, isTrue);

    totp.setKey(key);
    await tester.pump(TotpSetupViewModel.patience);
    expect(totp.showsWrongKey, isFalse);
    totp.setKey('');
    await tester.pump(TotpSetupViewModel.patience);
    expect(totp.showsWrongKey, isFalse);
    totp.dispose();
  });

  testWidgets('gets the next code when it changes', (tester) async {
    final totp = open()..setKey(key);
    await tester.pump();
    final seconds = totp.codeChangesIn;
    expect(seconds, inInclusiveRange(1, 30));
    fakes.items.totp = '111222';
    await tester.pump(const Duration(seconds: 31));
    await tester.pump();
    expect(totp.code, '111222');
    totp.dispose();
  });

  testWidgets('takes a scanned link', (tester) async {
    final totp = open();
    await totp.scan.execute(prompt);
    expect(totp.key, '');
    expect(totp.scanError, isNull);

    fakes.scanner.scanned = const Result.ok(link);
    await totp.scan.execute(prompt);
    await tester.pump();
    expect(totp.key, link);
    expect(totp.value, const FieldValue.otpAuth(link));
    expect(totp.period, 60);
    expect(totp.isComplete, isTrue);
    expect(fakes.autoLock.sheets, 2);
    totp.dispose();
  });

  testWidgets('scans the screen and images', (tester) async {
    final totp = open();
    fakes.scanner.found = const Result.ok([link]);
    await totp.scanScreen.execute();
    expect(totp.key, link);
    fakes.scanner.found = const Result.ok([]);
    await totp.scanImage.execute();
    expect(totp.scanError, AppError.scanNothingFound);
    // The key from before stays.
    expect(totp.key, link);
    expect((fakes.scanner.screens, fakes.scanner.images), (1, 1));
    totp.dispose();
  });

  testWidgets('says why a scan failed until the key changes', (tester) async {
    final totp = open();
    fakes.scanner.scanned = const Result.error(
      AppException(AppError.scanCameraDenied),
    );
    await totp.scan.execute(prompt);
    expect(totp.scanError, AppError.scanCameraDenied);
    totp.setKey('J');
    expect(totp.scanError, isNull);
    totp.dispose();
  });

  testWidgets('keeps the settings of a saved key', (tester) async {
    const saved = TotpValue(
      secret: 'JBSWY3DPEHPK3PXP',
      algorithm: TotpAlgorithm.sha256,
      digits: 8,
      period: 60,
      keepParts: {FieldPartName.issuer, FieldPartName.account},
    );
    final totp = open(saved);
    await tester.pump();
    expect(totp.value, saved);
    expect(totp.period, 60);
    expect(Uri.parse(fakes.items.previewed.single).queryParameters, {
      'secret': 'JBSWY3DPEHPK3PXP',
      'algorithm': 'sha256',
      'digits': '8',
      'period': '60',
    });
    totp.setKey('KRSXG5CTMVRXEZLU');
    expect(totp.value, saved.copyWith(secret: 'KRSXG5CTMVRXEZLU'));
    totp.dispose();
  });

  testWidgets('copies the code, never the key', (tester) async {
    final totp = open()..setKey(key);
    await tester.pump();
    await totp.copyCode.execute();
    expect(fakes.clipboard.sensitive, '481093');
    expect(totp.isCodeCopied, isTrue);
    await tester.pump(const Duration(seconds: 3));
    expect(totp.isCodeCopied, isFalse);
    totp.dispose();
  });
}
