import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/server_link/server_link_repository_local.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/scan/scan_prompt.dart';
import 'package:vossken_app/domain/models/sync/server_link.dart';
import 'package:vossken_app/domain/use_cases/scan/scan_qr_use_case.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/fakes/repositories/auto_lock_repository_fake.dart';
import '../../../../testing/fakes/repositories/scan_repository_fake.dart';

const _prompt = ScanPrompt(
  title: '',
  hint: '',
  details: '',
  close: '',
  instead: '',
  torch: '',
  hidden: '',
);

Matcher _appError(AppError error) => isA<Error<Object?>>().having(
  (result) => result.error,
  'error',
  isA<AppException>().having((e) => e.error, 'error', error),
);

void main() {
  late ScanRepositoryFake scanner;
  late ServerLinkRepositoryLocal links;
  late ScanQrUseCase useCase;

  setUp(() {
    scanner = ScanRepositoryFake();
    links = ServerLinkRepositoryLocal();
    useCase = ScanQrUseCase(
      scanRepository: scanner,
      autoLockRepository: AutoLockRepositoryFake(),
      serverLinkRepository: links,
    );
  });
  tearDown(() => links.dispose());

  test('a closed scanner is not an error', () async {
    final link = await useCase.scanServerLink(_prompt);
    expect((link as Ok<ServerLink?>).value, isNull);
    final totp = await useCase.scanTotp(_prompt);
    expect((totp as Ok<String?>).value, isNull);
  });

  for (final text in ['OTPAUTH://TOTP/a?secret=B', 'otpauth://totp/a']) {
    test('accepts $text', () async {
      scanner.scanned = Result.ok(text);
      expect((await useCase.scanTotp(_prompt) as Ok<String?>).value, text);
    });
  }

  for (final text in [
    'otpauth://hotp/a?secret=B',
    'https://example.com',
    'vossken://server?url=http://a.example',
    'hello',
  ]) {
    test('refuses $text', () async {
      scanner.scanned = Result.ok(text);
      expect(
        await useCase.scanTotp(_prompt),
        _appError(AppError.scanNotTotpCode),
      );
      expect(
        await useCase.scanServerLink(_prompt),
        _appError(AppError.scanNotServerCode),
      );
      expect(links.pending, isNull);
    });
  }

  group('a picture', () {
    test('can have other codes too', () async {
      scanner.found = const Result.ok(['https://a.b', 'otpauth://totp/a?b=c']);
      for (final scan in [useCase.scanTotpOnScreen, useCase.scanTotpInImage]) {
        expect((await scan() as Ok<String?>).value, 'otpauth://totp/a?b=c');
      }
      expect((scanner.screens, scanner.images), (1, 1));
    });

    test('says what is missing', () async {
      expect((await useCase.scanTotpOnScreen() as Ok<String?>).value, isNull);
      scanner.found = const Result.ok([]);
      expect(
        await useCase.scanTotpOnScreen(),
        _appError(AppError.scanNothingFound),
      );
      scanner.found = const Result.ok(['https://a.b']);
      expect(
        await useCase.scanTotpInImage(),
        _appError(AppError.scanNotTotpCode),
      );
    });
  });
}
