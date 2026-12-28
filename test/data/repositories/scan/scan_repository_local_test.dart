import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/scan/scan_repository_local.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/scan/scan_prompt.dart';
import 'package:vossken_app/utils/result.dart';
import 'package:vossken_scan/vossken_scan.dart';

import '../../../../testing/fakes/vossken_scan_fake.dart';

void main() {
  const prompt = ScanPrompt(
    title: 'title',
    hint: 'hint',
    details: 'details',
    close: 'close',
    instead: 'instead',
    torch: 'torch',
    hidden: 'hidden',
  );
  late VosskenScanFake scanner;
  late ValueNotifier<bool> isUnlocked;
  late ScanRepositoryLocal repository;

  setUp(() {
    scanner = VosskenScanFake();
    isUnlocked = ValueNotifier(true);
    addTearDown(isUnlocked.dispose);
    repository = ScanRepositoryLocal(
      scanner: scanner,
      vaultState: isUnlocked,
      isUnlocked: () => isUnlocked.value,
    );
  });

  test('returns the scanned text', () async {
    final scan = repository.scan(prompt);
    scanner.finish('text');
    expect(await scan, _ok('text'));
    final texts = scanner.texts.single;
    expect(
      [
        texts.title,
        texts.hint,
        texts.details,
        texts.close,
        texts.instead,
        texts.torch,
        texts.hidden,
      ],
      ['title', 'hint', 'details', 'close', 'instead', 'torch', 'hidden'],
    );
  });

  test('scans pictures', () async {
    expect((await repository.scanScreen() as Ok<List<String>?>).value, isNull);
    scanner.found = ['a', 'b'];
    expect((await repository.scanImage() as Ok<List<String>?>).value, [
      'a',
      'b',
    ]);
    scanner.pictureError = ScanErrorCode.screenUnavailable;
    final result = await repository.scanScreen() as Error<List<String>?>;
    expect(
      (result.error as AppException).error,
      AppError.scanScreenUnavailable,
    );
  });

  test('locking the vault closes the scanner', () async {
    final scan = repository.scan(prompt);
    isUnlocked.value = false;
    expect(await scan, _ok(null));
    expect(scanner.closes, 1);
  });

  test('a second scan does not disturb the open one', () async {
    final scan = repository.scan(prompt);
    expect(await repository.scan(prompt), _ok(null));
    expect(scanner.texts, hasLength(1));
    isUnlocked.value = false;
    expect(await scan, _ok(null));
  });

  test('stays open while the vault was never unlocked', () async {
    isUnlocked.value = false;
    expect(scanner.closes, 0);
    final scan = repository.scan(prompt);
    isUnlocked.value = true;
    expect(scanner.closes, 0);
    await repository.close();
    expect(await scan, _ok(null));
  });

  test('failures', () async {
    for (final (code, matcher) in [
      (ScanErrorCode.busy, _ok(null)),
      (ScanErrorCode.denied, _error(AppError.scanCameraDenied)),
      (ScanErrorCode.unavailable, _error(AppError.scanUnavailable)),
      (ScanErrorCode.tooLarge, _error(AppError.scanTooLarge)),
      (ScanErrorCode.failed, _error(AppError.scanFailed)),
    ]) {
      final scan = repository.scan(prompt);
      scanner.fail(code);
      expect(await scan, matcher, reason: code.name);
    }
  });

  test('stops listening with dispose', () async {
    final scan = repository.scan(prompt);
    repository.dispose();
    isUnlocked.value = false;
    expect(scanner.closes, 0);
    scanner.finish('text');
    await scan;
  });
}

Matcher _ok(String? value) =>
    isA<Ok<String?>>().having((ok) => ok.value, 'value', value);

Matcher _error(AppError error) => isA<Error<Object?>>().having(
  (result) => (result.error as AppException).error,
  'error',
  error,
);
