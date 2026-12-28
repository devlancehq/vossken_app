import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vossken_app/data/repositories/link/link_repository_local.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/utils/result.dart';

void main() {
  test('opens web links in the browser', () async {
    final opened = <(String, LaunchMode)>[];
    final repository = LinkRepositoryLocal(
      launch: (link, {mode = LaunchMode.platformDefault}) async {
        opened.add(('$link', mode));
        return true;
      },
    );
    for (final link in ['https://example.com/a?b=c', 'http://example.com']) {
      expect(await repository.open(Uri.parse(link)), isA<Ok<void>>());
      expect(opened.last, (link, LaunchMode.externalApplication));
    }
  });

  test('refuses everything else without launching it', () async {
    final repository = LinkRepositoryLocal(
      launch: (link, {mode = LaunchMode.platformDefault}) =>
          fail('launched $link'),
    );
    for (final link in [
      'javascript:alert(1)',
      'file:///etc/hosts',
      'tel:123',
      'example.com',
      'https:///path',
      '',
    ]) {
      expect(await repository.open(Uri.parse(link)), _notOpened, reason: link);
    }
  });

  test('reports a link that no app opened', () async {
    for (final launch in <LaunchLink>[
      (link, {mode = LaunchMode.platformDefault}) async => false,
      (link, {mode = LaunchMode.platformDefault}) =>
          throw PlatformException(code: 'x'),
    ]) {
      final repository = LinkRepositoryLocal(launch: launch);
      expect(
        await repository.open(Uri.parse('https://example.com')),
        _notOpened,
      );
    }
  });
}

final _notOpened = isA<Error<void>>().having(
  (result) => (result.error as AppException).error,
  'error',
  AppError.linkNotOpened,
);
