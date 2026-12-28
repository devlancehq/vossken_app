import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/backup/import_result.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/main.dart';
import 'package:vossken_app/ui/onboarding/widgets/restore_vault_screen.dart';
import 'package:vossken_app/ui/onboarding/widgets/vault_restored_screen.dart';
import 'package:vossken_app/ui/onboarding/widgets/welcome_screen.dart';
import 'package:vossken_app/ui/settings/widgets/password_change_form.dart';
import 'package:vossken_app/ui/unlock/widgets/unlock_screen.dart';
import 'package:vossken_app/ui/vault/widgets/vault_screen.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';

/// Runs the whole app and restores a backup as a user does.
void main() {
  const platforms = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  });
  bool isDesktop() => defaultTargetPlatform == TargetPlatform.macOS;
  Finder field(String key) => find.descendant(
    of: find.byKey(ValueKey(key)),
    matching: find.byType(EditableText),
  );
  final password = field('password');
  final secretKey = field('secretKey');

  const partly = ImportResult(
    added: 23,
    updated: 0,
    deleted: 0,
    conflicts: 0,
    skipped: 1,
    skippedIds: ['a'],
    skippedUnreadable: 1,
  );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<AppFakes> open(
    WidgetTester tester, {
    Size? size,
    double textScale = 1,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize =
          size ?? (isDesktop() ? const Size(1280, 800) : const Size(390, 852));
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final fakes = AppFakes();
    await tester.pumpWidget(
      MultiProvider(providers: fakes.providers, child: const MainApp()),
    );
    await tester.pumpAndSettle();
    await tap(tester, find.text('I already have a vault'));
    await tap(tester, find.text('Restore from a backup file'));
    expect(find.byType(RestoreVaultScreen), findsOneWidget);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    await tester.pumpAndSettle();
    return fakes;
  }

  Future<void> pick(WidgetTester tester) =>
      tap(tester, find.text('Choose a backup file'));

  Future<void> type(WidgetTester tester) async {
    await tester.enterText(password, 'right');
    await tester.enterText(secretKey, 'V1-KEY');
    await tester.pump();
  }

  testWidgets('makes a backup the vault', variant: platforms, (tester) async {
    final fakes = await open(tester);
    expect(password, findsNothing);
    await pick(tester);
    expect(find.text('vossken-backup'), findsOneWidget);
    expect(find.text('Nov 12, 2026 · 48\u00A0KB'), findsOneWidget);
    await tester.tap(find.text('Restore vault'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(fakes.log, isNot(contains('restore')));

    await type(tester);
    await tap(tester, find.text('Restore vault'));
    expect(find.byType(VaultRestoredScreen), findsOneWidget);
    expect(find.text('1 entry restored'), findsOneWidget);
    expect(fakes.secretKeys.stored, 'V1-KEY'.codeUnits);
    await tap(tester, find.text('Open vault'));
    expect(find.byType(VaultScreen), findsOneWidget);
    expect(find.byType(VaultRestoredScreen), findsNothing);
  });

  testWidgets('shows what is wrong at the field', variant: platforms, (
    tester,
  ) async {
    final fakes = await open(tester);
    await pick(tester);
    await type(tester);
    for (final (error, message, focused) in [
      (VosskenError.wrongPassword, 'doesn’t open this backup', password),
      (VosskenError.invalidArgument, 'has a typo', secretKey),
    ]) {
      fakes.backups.restored = Result.error(VosskenException(error, 'Test'));
      await tap(tester, find.text('Restore vault'));
      expect(find.textContaining(message), findsOneWidget);
      final field = tester.widget<EditableText>(focused);
      expect(field.controller.text, isNotEmpty);
      // A phone's keyboard would cover the message.
      expect(field.focusNode.hasFocus, isDesktop());
    }
    expect(fakes.session.state, VaultState.none);
  });

  testWidgets('refuses other files', variant: platforms, (tester) async {
    final fakes = await open(tester);
    fakes.backups.infoResult = const Result.error(
      VosskenException(VosskenError.invalidArgument, 'Test'),
    );
    await pick(tester);
    expect(find.textContaining('This file can’t be used'), findsOneWidget);
    expect(password, findsNothing);
  });

  testWidgets('can’t be left while it runs', variant: platforms, (
    tester,
  ) async {
    final fakes = await open(tester);
    await pick(tester);
    await type(tester);
    final gate = fakes.backups.restoreGate = Completer();
    await tester.ensureVisible(find.text('Restore vault'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restore vault'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    // The vault is already open, but its Secret Key isn't stored yet.
    expect(fakes.session.isUnlocked, isTrue);
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(RestoreVaultScreen), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(VaultRestoredScreen), findsOneWidget);
  });

  testWidgets('goes back to Welcome', variant: platforms, (tester) async {
    final fakes = await open(tester);
    await pick(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.byType(RestoreVaultScreen), findsNothing);
    expect(fakes.log, contains('discardPicked'));
  });

  testWidgets('tells what was skipped and what is next', variant: platforms, (
    tester,
  ) async {
    final fakes = await open(tester);
    fakes.backups.restored = const Result.ok(partly);
    await pick(tester);
    await type(tester);
    await tap(tester, find.text('Restore vault'));
    expect(find.text('23 of 24 entries restored'), findsOneWidget);
    expect(find.textContaining('is damaged and was skipped'), findsOneWidget);
    await tap(tester, find.text('Change master password'));
    expect(find.byType(PasswordChangeForm), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(VaultRestoredScreen), findsOneWidget);

    await fakes.session.lock();
    await tester.pumpAndSettle();
    expect(find.byType(UnlockScreen), findsOneWidget);
  });

  for (final (label, size, scale) in [
    ('small screens', const Size(320, 568), 1.0),
    ('large text', null, 2.0),
  ]) {
    testWidgets('fits $label', variant: platforms, (tester) async {
      final fakes = await open(
        tester,
        size: isDesktop() && size != null ? const Size(720, 480) : size,
        textScale: scale,
      );
      await pick(tester);
      await type(tester);
      fakes.backups.restored = const Result.error(
        VosskenException(VosskenError.wrongPassword, 'Test'),
      );
      await tap(tester, find.text('Restore vault'));
      expect(tester.takeException(), isNull);
      fakes.backups.restored = const Result.ok(partly);
      await tap(tester, find.text('Restore vault'));
      expect(find.byType(VaultRestoredScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
