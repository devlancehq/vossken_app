import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/clipboard/clipboard_repository_local.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/fakes/vossken_shield_fake.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  final copiedAt = DateTime.utc(2026);
  late VosskenShieldFake shield;
  late ClipboardRepositoryLocal repository;

  setUp(() {
    shield = VosskenShieldFake();
    addTearDown(shield.close);
    repository = ClipboardRepositoryLocal(shield: shield, now: () => copiedAt);
    addTearDown(repository.dispose);
  });

  void handlePlatform(Future<Object?>? Function(MethodCall) handler) {
    messenger.setMockMethodCallHandler(SystemChannels.platform, handler);
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
  }

  test('a copied secret is remembered until it is cleared', () async {
    var notified = 0;
    repository.addListener(() => notified++);
    final value = utf8.encode('secret');
    expect(await repository.copySensitive(value), isA<Ok<void>>());
    expect(value, everyElement(0));
    expect(shield.clipboard, 'secret');
    expect(repository.lastCopy, copiedAt);

    expect(await repository.clear(), isA<Ok<void>>());
    expect(shield.clipboard, isNull);
    expect(repository.lastCopy, isNull);
    expect(notified, 2);
  });

  test('copied secrets expire after 30 seconds unless changed', () async {
    await repository.copySensitive(utf8.encode('secret'));
    expect(shield.expiry, const Duration(seconds: 30));

    repository.setExpiry(const Duration(minutes: 5));
    await repository.copySensitive(utf8.encode('secret'));
    expect(shield.expiry, const Duration(minutes: 5));

    repository.setExpiry(null);
    await repository.copySensitive(utf8.encode('secret'));
    expect(shield.expiry, isNull);
  });

  test('a failed copy is not remembered', () async {
    shield.fails = true;
    expect(await repository.copySensitive(utf8.encode('secret')), _failed);
    expect(repository.lastCopy, isNull);
  });

  test('a failed clear can be tried again', () async {
    await repository.copySensitive(utf8.encode('secret'));
    shield.fails = true;
    expect(await repository.clear(), _failed);
    expect(repository.lastCopy, copiedAt);
  });

  test('plain text is not treated as a secret', () async {
    String? text;
    handlePlatform((call) async {
      final arguments = call.arguments as Object?;
      if (call.method == 'Clipboard.setData') {
        text = (arguments! as Map<Object?, Object?>)['text'] as String?;
      }
      return call.method == 'Clipboard.getData' ? {'text': text} : null;
    });
    expect(await repository.copyPlain('plain'), isA<Ok<void>>());
    expect(shield.clipboard, isNull);
    expect(repository.lastCopy, isNull);
    final pasted = await repository.paste();
    expect((pasted as Ok<String?>).value, 'plain');
  });

  test('an empty clipboard is null and a failure is an error', () async {
    handlePlatform((_) async => null);
    expect((await repository.paste() as Ok<String?>).value, isNull);
    handlePlatform((_) => throw PlatformException(code: 'x'));
    expect(await repository.paste(), _failed);
    expect(await repository.copyPlain('plain'), _failed);
  });
}

final _failed = isA<Error<Object?>>().having(
  (result) => (result.error as AppException).error,
  'error',
  AppError.clipboardFailed,
);
