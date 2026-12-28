import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/screen_protection/screen_protection_repository_local.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/fakes/vossken_shield_fake.dart';

void main() {
  late VosskenShieldFake shield;
  late ScreenProtectionRepositoryLocal repository;

  setUp(() {
    shield = VosskenShieldFake();
    addTearDown(shield.close);
    repository = ScreenProtectionRepositoryLocal(shield: shield);
  });

  test('start covers the app and follows screen capture', () async {
    shield
      ..isCaptured = true
      ..coverBlocksCapture = true;
    expect(await repository.start(), isA<Ok<void>>());
    expect(shield.isCovered, isTrue);
    expect(repository.isCaptured, isTrue);
    expect(repository.isAppWideFixed, isTrue);

    var notified = 0;
    repository.addListener(() => notified++);
    shield.captures.add(false);
    await pumpEventQueue();
    expect(repository.isCaptured, isFalse);
    expect(notified, 1);
  });

  test('an unknown capture state counts as captured', () async {
    shield.fails = true;
    expect(await repository.start(), isA<Error<void>>());
    expect(repository.isCaptured, isTrue);
    expect(repository.isAppWideFixed, isFalse);
  });

  test('stays on until every screen released it', () async {
    await repository.protect();
    await repository.protect();
    await repository.release();
    expect(repository.isProtecting, isTrue);
    expect(shield.secureCalls, [true]);

    await repository.release();
    await repository.release();
    expect(repository.isProtecting, isFalse);
    expect(shield.secureCalls, [true, false]);
  });

  test('overlapping calls never leave a secret unprotected', () async {
    await repository.setAppWide(enabled: true);
    await Future.wait([
      repository.protect(),
      repository.setAppWide(enabled: false),
    ]);
    expect(shield.isSecure, isTrue);

    await Future.wait([
      repository.release(),
      repository.protect(),
      repository.setAppWide(enabled: false),
    ]);
    expect(repository.isProtecting, isTrue);
    expect(shield.isSecure, isTrue);
  });

  test('a failure is reported to every caller', () async {
    shield.fails = true;
    expect(
      await Future.wait([repository.protect(), repository.protect()]),
      everyElement(isA<Error<void>>()),
    );
    expect(repository.isProtecting, isFalse);
    expect(await repository.setAppWide(enabled: true), isA<Error<void>>());
    expect(repository.isAppWide, isFalse);
  });

  test('app-wide protection and secret screens hold it separately', () async {
    await repository.setAppWide(enabled: true);
    await repository.protect();
    await repository.release();
    expect(shield.isSecure, isTrue);

    await repository.protect();
    await repository.setAppWide(enabled: false);
    expect(shield.isSecure, isTrue);
    await repository.release();
    expect(shield.isSecure, isFalse);
  });

  test('release does not notify inside the caller', () async {
    await repository.protect();
    var notified = 0;
    repository.addListener(() => notified++);
    final released = repository.release();
    expect(notified, 0);
    await released;
    expect(notified, 1);
  });

  test('a release that ends after dispose is fine', () async {
    await repository.protect();
    final released = repository.release();
    repository.dispose();
    expect(await released, isA<Ok<void>>());
    expect(shield.isSecure, isFalse);
  });
}
