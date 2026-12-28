import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/backup/backup_info.dart';
import 'package:vossken_app/domain/models/backup/import_mode.dart';
import 'package:vossken_app/domain/models/backup/import_progress.dart';
import 'package:vossken_app/domain/models/backup/import_result.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/main.dart';
import 'package:vossken_app/ui/settings/widgets/backup_import_screen.dart';
import 'package:vossken_app/ui/settings/widgets/settings_screen.dart';
import 'package:vossken_app/ui/unlock/widgets/unlock_screen.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';

/// Runs the whole app and imports a backup as a user does.
void main() {
  const platforms = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  });
  bool isDesktop() => defaultTargetPlatform == TargetPlatform.macOS;
  final password = find.descendant(
    of: find.byKey(const ValueKey('password')),
    matching: find.byType(EditableText),
  );
  final secretKey = find.descendant(
    of: find.byKey(const ValueKey('secretKey')),
    matching: find.byType(EditableText),
  );

  const everything = ImportResult(
    added: 11,
    updated: 12,
    deleted: 13,
    conflicts: 14,
    skipped: 6,
    skippedIds: [],
    skippedUnreadable: 1,
    skippedDamagedHere: 2,
    skippedUnsupported: 3,
    unchanged: 15,
    keptNewer: 16,
    deletedHereItems: 4,
    deletedHereFolders: 1,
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
    bool sameVault = true,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize =
          size ?? (isDesktop() ? const Size(1280, 800) : const Size(390, 852));
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final fakes = AppFakes()..unlock();
    fakes.session.onDisk = VaultState.unlocked;
    fakes.backups.infoResult = Result.ok(
      BackupInfo(
        exportedAt: DateTime.utc(2026, 11, 12, 12),
        sameVault: sameVault,
        bytes: 48000,
      ),
    );
    await tester.pumpWidget(
      MultiProvider(providers: fakes.providers, child: const MainApp()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Import or restore'));
    expect(find.byType(BackupImportScreen), findsOneWidget);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    await tester.pumpAndSettle();
    return fakes;
  }

  Future<void> pick(WidgetTester tester) =>
      tap(tester, find.text('Choose a backup file'));

  Future<void> import(WidgetTester tester) async {
    await tester.enterText(password, 'right');
    await tester.pump();
    await tap(tester, find.text('Merge backup'));
  }

  testWidgets('merges a backup', variant: platforms, (tester) async {
    final fakes = await open(tester);
    await pick(tester);
    expect(find.text('vossken-backup'), findsOneWidget);
    expect(
      find.text('From this vault · Nov 12, 2026 · 48\u00A0KB'),
      findsOneWidget,
    );
    expect(secretKey, findsNothing);
    await tap(tester, find.text('Merge backup'));
    expect(fakes.log, isNot(contains('import')));

    await import(tester);
    expect(fakes.backups.importedMode, ImportMode.merge);
    expect(find.text('Backup imported'), findsOneWidget);
    expect(find.text('Added'), findsOneWidget);
    expect(find.text('Updated'), findsNothing);
    await tap(tester, find.text('Done'));
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.byType(BackupImportScreen), findsNothing);
  });

  testWidgets('replaces only when confirmed', variant: platforms, (
    tester,
  ) async {
    final fakes = await open(tester);
    await pick(tester);
    await tester.enterText(password, 'right');
    await tap(tester, find.text('Replace this vault'));
    await tap(tester, find.text('Replace vault'));
    expect(find.text('Replace this vault?'), findsOneWidget);
    expect(find.textContaining('“vossken-backup”'), findsOneWidget);
    await tap(tester, find.text('Cancel').last);
    expect(fakes.log, isNot(contains('import')));

    await tap(tester, find.text('Replace vault'));
    await tap(tester, find.text('Replace vault').last);
    expect(fakes.backups.importedMode, ImportMode.replace);
    expect(find.text('Vault replaced'), findsOneWidget);
    expect(find.text('Restored from the backup'), findsOneWidget);
  });

  testWidgets('shows what is wrong at the field', variant: platforms, (
    tester,
  ) async {
    final fakes = await open(tester);
    await pick(tester);
    fakes.backups.imported = const Result.error(
      VosskenException(VosskenError.wrongPassword, 'Test'),
    );
    await import(tester);
    expect(find.textContaining('doesn’t open this backup'), findsOneWidget);
    final field = tester.widget<EditableText>(password);
    expect(field.controller.text, 'right');
    expect(field.focusNode.hasFocus, isTrue);
  });

  testWidgets('asks for the keys of another vault', variant: platforms, (
    tester,
  ) async {
    final fakes = await open(tester, sameVault: false);
    await pick(tester);
    expect(find.textContaining('From another vault'), findsOneWidget);
    expect(find.textContaining('adds its items twice'), findsOneWidget);
    await tester.enterText(secretKey, 'V1-KEY');
    fakes.backups.imported = const Result.error(
      VosskenException(VosskenError.invalidArgument, 'Test'),
    );
    await import(tester);
    expect(find.textContaining('has a typo'), findsOneWidget);
    expect(
      tester.widget<EditableText>(secretKey).focusNode.hasFocus,
      // A phone's keyboard would cover the message.
      isDesktop(),
    );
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

  testWidgets('shows the progress and can’t be left', variant: platforms, (
    tester,
  ) async {
    final fakes = await open(tester);
    await pick(tester);
    final gate = fakes.backups.importGate = Completer();
    fakes.backups.progress = const ImportProgress(
      step: ImportStep.checking,
      done: 3,
      total: 9,
    );
    await tester.enterText(password, 'right');
    await tester.pump();
    await tester.ensureVisible(find.text('Merge backup'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Merge backup'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Importing backup'), findsOneWidget);
    expect(find.text('3 of 9 entries'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Importing backup'), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('Backup imported'), findsOneWidget);
  });

  testWidgets('brings back what was deleted here', variant: platforms, (
    tester,
  ) async {
    final fakes = await open(tester);
    fakes.backups.imported = const Result.ok(everything);
    await pick(tester);
    await import(tester);
    for (final text in ['11', '12', '13', '14', '15', '16']) {
      expect(find.text(text), findsOneWidget);
    }
    expect(find.textContaining('and was skipped'), findsOneWidget);
    expect(find.textContaining('were left as they are'), findsOneWidget);
    expect(find.textContaining('and were skipped'), findsOneWidget);
    expect(find.textContaining('5 entries in the backup'), findsOneWidget);
    await tap(tester, find.text('Bring back'));
    expect(fakes.log, contains('restoreDeleted'));
    expect(find.text('Brought back'), findsOneWidget);
    expect(find.text('Bring back'), findsNothing);
  });

  testWidgets('leaves when the vault locks', variant: platforms, (
    tester,
  ) async {
    final fakes = await open(tester);
    await pick(tester);
    await fakes.session.lock();
    await tester.pumpAndSettle();
    expect(find.byType(UnlockScreen), findsOneWidget);
    expect(find.byType(BackupImportScreen), findsNothing);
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
        sameVault: false,
      );
      await pick(tester);
      await tester.enterText(secretKey, 'V1-KEY');
      fakes.backups.imported = const Result.error(
        VosskenException(VosskenError.wrongPassword, 'Test'),
      );
      await import(tester);
      expect(tester.takeException(), isNull);
      await tap(tester, find.text('Replace this vault'));
      await tap(tester, find.text('Replace vault'));
      expect(tester.takeException(), isNull);
      await tap(tester, find.text('Cancel').last);
      await tap(tester, find.text('Merge into this vault'));
      fakes.backups.imported = const Result.ok(everything);
      await tap(tester, find.text('Merge backup'));
      expect(find.text('Backup imported'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
