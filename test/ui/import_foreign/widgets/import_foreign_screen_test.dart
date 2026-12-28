import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/import_foreign/column_choice.dart';
import 'package:vossken_app/domain/models/import_foreign/column_kind.dart';
import 'package:vossken_app/domain/models/import_foreign/direct_transfer.dart';
import 'package:vossken_app/domain/models/import_foreign/foreign_app.dart';
import 'package:vossken_app/domain/models/import_foreign/foreign_column.dart';
import 'package:vossken_app/domain/models/import_foreign/foreign_import_result.dart';
import 'package:vossken_app/domain/models/import_foreign/foreign_preview.dart';
import 'package:vossken_app/domain/models/import_foreign/import_counts.dart';
import 'package:vossken_app/domain/models/import_foreign/not_imported_counts.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/main.dart';
import 'package:vossken_app/ui/import_foreign/widgets/desktop/column_row_desktop.dart';
import 'package:vossken_app/ui/import_foreign/widgets/import_foreign_screen.dart';
import 'package:vossken_app/ui/settings/widgets/settings_screen.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';

/// Runs the whole app and imports another app's export as a user does.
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
    bool canReceive = false,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize =
          size ?? (isDesktop() ? const Size(1280, 800) : const Size(390, 852));
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final fakes = AppFakes()..unlock();
    fakes.session.onDisk = VaultState.unlocked;
    fakes.exports.transfer = DirectTransfer(
      isAvailable: canReceive,
      systemVersion: '18.6',
    );
    await tester.pumpWidget(
      MultiProvider(providers: fakes.providers, child: const MainApp()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Import from another app'));
    expect(find.byType(ImportForeignScreen), findsOneWidget);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    await tester.pumpAndSettle();
    return fakes;
  }

  void bitwarden(AppFakes fakes) => fakes.exports
    ..previewed = ((app, password) => switch (password) {
      '' || 'right' => Result.ok(
        ForeignPreview(
          fileSha256: 'sha',
          app: app,
          passwordProtected: true,
          needsPassword: password.isEmpty,
          folderName: 'Imported from Bitwarden · 2026-12-26',
          counts: const ImportCounts(
            items: 24,
            logins: 21,
            cards: 2,
            notes: 1,
            folders: 6,
          ),
          notImported: const NotImportedCounts(
            passkeys: 2,
            attachments: 4,
            identities: 1,
          ),
          skippedCount: 3,
          warningCount: 1,
        ),
      ),
      _ => const Result.error(
        VosskenException(VosskenError.wrongPassword, 'Test'),
      ),
    })
    ..committed = const Result.ok(
      ForeignImportResult(
        folderId: 'new',
        folderName: 'Imported from Bitwarden · 2026-12-26',
        added: 24,
        counts: ImportCounts(items: 24, folders: 6),
        skippedCount: 3,
      ),
    );

  void csv(AppFakes fakes) => fakes.exports.previewed = (app, _) => Result.ok(
    ForeignPreview(
      fileSha256: 'sha',
      app: app,
      passwordProtected: false,
      needsPassword: false,
      folderName: 'Imported from CSV file · 2026-12-26',
      counts: const ImportCounts(items: 4, logins: 4),
      columns: const [
        ForeignColumn(name: 'title', kind: ColumnKind.name),
        ForeignColumn(name: 'door code', kind: ColumnKind.text, hide: true),
        ForeignColumn(name: ' ', kind: ColumnKind.password),
      ],
    ),
  );

  testWidgets('imports a Bitwarden export', variant: platforms, (
    tester,
  ) async {
    final fakes = await open(tester);
    bitwarden(fakes);
    expect(find.text('Google Password Manager'), findsOneWidget);
    expect(find.text('GP'), findsOneWidget);
    await tap(tester, find.text('Bitwarden'));
    expect(find.text('Export from Bitwarden'), findsOneWidget);
    await tap(tester, find.text('Choose file'));
    expect(find.text('From Bitwarden · password protected'), findsOneWidget);

    await tester.enterText(password, 'wrong');
    await tester.pump();
    await tap(tester, find.text('Open file'));
    expect(
      find.textContaining('This password doesn’t open the file.'),
      findsOneWidget,
    );
    await tester.enterText(password, 'right');
    await tester.pump();
    await tap(tester, find.text('Open file'));
    expect(find.text('Check before importing'), findsOneWidget);
    expect(find.text('21'), findsOneWidget);
    expect(find.text('Identities'), findsOneWidget);
    // Three were skipped, and one of them is the identity.
    expect(find.text('Empty or broken rows'), findsOneWidget);
    expect(find.textContaining('Keep them in Bitwarden'), findsOneWidget);

    await tap(tester, find.text('Import 24 items'));
    expect(find.text('Import done'), findsOneWidget);
    expect(
      find.text('24 items added to “Imported from Bitwarden · 2026-12-26”.'),
      findsOneWidget,
    );
    expect(find.text('7'), findsOneWidget);
    await tap(tester, find.text('Delete export file'));
    expect(fakes.log, contains('delete'));
    expect(
      find.textContaining('The export file is deleted.'),
      findsOneWidget,
    );
    expect(find.text('Delete export file'), findsNothing);

    await tap(tester, find.text('Open folder'));
    expect(find.byType(ImportForeignScreen), findsNothing);
    expect(fakes.log, contains('release'));
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.byType(ImportForeignScreen), findsNothing);
  });

  testWidgets('matches the columns of a CSV file', variant: platforms, (
    tester,
  ) async {
    final fakes = await open(tester);
    csv(fakes);
    await tap(tester, find.text('CSV file'));
    await tap(tester, find.text('Choose file'));
    expect(find.text('3 columns · 4 rows'), findsOneWidget);
    expect(find.text('Column 3'), findsOneWidget);
    expect(find.text('→ Password · always hidden'), findsOneWidget);
    expect(find.text('Hide value'), findsOneWidget);

    await tap(tester, find.text('door code'));
    await tap(tester, find.text('Note').last);
    expect(find.text('→ Note'), findsOneWidget);
    expect(find.text('Hide value'), findsNothing);
    await tap(tester, find.text('Continue'));
    expect(fakes.exports.columns, const [
      ColumnChoice(kind: ColumnKind.name),
      ColumnChoice(kind: ColumnKind.note, hide: true),
      ColumnChoice(kind: ColumnKind.password),
    ]);
    expect(find.text('Import 4 items'), findsOneWidget);
  });

  testWidgets('says what is wrong with a file', variant: platforms, (
    tester,
  ) async {
    final fakes = await open(tester);
    fakes.exports.previewed = (_, _) => const Result.error(
      VosskenException(VosskenError.importFormat, 'Test'),
    );
    await tap(tester, find.text('Firefox'));
    await tap(tester, find.text('Choose file'));
    expect(
      find.textContaining('This file isn’t an export from Firefox.'),
      findsOneWidget,
    );
    expect(find.text('Choose file'), findsOneWidget);
  });

  testWidgets('goes back a step at a time', variant: platforms, (
    tester,
  ) async {
    final fakes = await open(tester);
    await tap(tester, find.text('Edge'));
    await tap(tester, find.text('Choose file'));
    expect(find.text('Check before importing'), findsOneWidget);

    Future<void> back(String desktopLabel) async {
      if (isDesktop()) return tap(tester, find.text(desktopLabel).first);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }

    await back('Export from Edge');
    expect(find.text('Choose file'), findsOneWidget);
    expect(fakes.log, contains('release'));
    await back('Import from another app');
    expect(find.text('Browsers'), isDesktop() ? findsOneWidget : anything);
    expect(find.text('Firefox'), findsOneWidget);
    if (isDesktop()) {
      await tester.tap(find.text('Settings').first);
      await tester.pumpAndSettle();
    } else {
      await back('');
    }
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.byType(ImportForeignScreen), findsNothing);
  });

  testWidgets('needs something to import', variant: platforms, (tester) async {
    final fakes = await open(tester);
    fakes.exports.previewed = (app, _) => Result.ok(
      ForeignPreview(
        fileSha256: 'sha',
        app: app,
        passwordProtected: false,
        needsPassword: false,
        folderName: 'Imported',
      ),
    );
    await tap(tester, find.text('Chrome'));
    await tap(tester, find.text('Choose file'));
    expect(
      find.text('There is nothing to import in this file.'),
      findsOneWidget,
    );
    await tap(tester, find.text('Import 0 items'));
    expect(fakes.log, isNot(contains('commit')));
  });

  testWidgets('explains the export of every app', variant: platforms, (
    tester,
  ) async {
    await open(tester);
    for (final app in ForeignApp.values.take(8)) {
      final name = switch (app) {
        ForeignApp.brave => 'Brave',
        ForeignApp.chrome => 'Chrome',
        ForeignApp.edge => 'Edge',
        ForeignApp.firefox => 'Firefox',
        ForeignApp.safari => 'Safari',
        ForeignApp.apple => 'Apple Passwords',
        ForeignApp.bitwarden => 'Bitwarden',
        _ => 'Google Password Manager',
      };
      await tap(tester, find.text(name));
      expect(
        find.text(switch (app) {
          ForeignApp.apple when isDesktop() => 'Import from $name',
          ForeignApp.apple => name,
          _ => 'Export from $name',
        }),
        findsWidgets,
      );
      final isOnComputer = find.textContaining(
        'Export your passwords on a computer',
      );
      expect(
        isOnComputer,
        switch (defaultTargetPlatform) {
          TargetPlatform.macOS => findsNothing,
          TargetPlatform.iOS =>
            {
                  ForeignApp.safari,
                  ForeignApp.apple,
                  ForeignApp.bitwarden,
                }.contains(app)
                ? findsNothing
                : findsOneWidget,
          _ =>
            {ForeignApp.edge, ForeignApp.firefox}.contains(app)
                ? findsOneWidget
                : findsNothing,
        },
      );
      if (isDesktop()) {
        await tap(tester, find.text('Import from another app').first);
      } else {
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }
    }
  });

  void sent(AppFakes fakes, String sender) =>
      fakes.exports
        ..previewed = ((app, _) => Result.ok(
          ForeignPreview(
            fileSha256: 'sha',
            app: app,
            sender: sender,
            passwordProtected: false,
            needsPassword: false,
            folderName: 'Imported from $sender · 2026-12-28',
            counts: const ImportCounts(items: 160, logins: 160, passkeys: 12),
          ),
        ));

  testWidgets(
    'gets the passwords of Google Password Manager',
    variant: TargetPlatformVariant.only(TargetPlatform.android),
    (tester) async {
      final fakes = await open(tester, canReceive: true);
      sent(fakes, 'Google Password Manager');
      await tap(tester, find.text('Google Password Manager'));
      expect(find.text('Straight to Vossken'), findsOneWidget);

      await tap(tester, find.text('Use a file instead'));
      expect(
        find.text('Export from Google Password Manager'),
        findsOneWidget,
      );
      expect(find.text('Choose file'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      await tap(tester, find.text('Continue'));
      expect(find.text('Sent straight to Vossken'), findsOneWidget);
      expect(find.text('Change'), findsNothing);
      expect(find.text('12'), findsOneWidget);
      await tap(tester, find.text('Import 160 items'));
      expect(
        find.textContaining('still in Google Password Manager too'),
        findsOneWidget,
      );
      expect(find.text('Delete export file'), findsNothing);
    },
  );

  testWidgets(
    'sends owners of an older iPhone to Safari',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      await open(tester);
      await tap(tester, find.text('Apple Passwords'));
      expect(find.textContaining('This iPhone has iOS 18.6.'), findsOneWidget);
      expect(find.text('Choose file'), findsNothing);
      await tap(tester, find.text('Import from Safari'));
      expect(find.text('Export from Safari'), findsOneWidget);
      expect(find.text('Choose file'), findsOneWidget);
    },
  );

  testWidgets(
    'explains how Apple Passwords sends its data',
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
    (tester) async {
      await open(tester, canReceive: true);
      await tap(tester, find.text('Apple Passwords'));
      expect(find.text('Choose Vossken'), findsOneWidget);
      expect(
        find.text('Choose file'),
        isDesktop() ? findsOneWidget : findsNothing,
      );
      expect(
        find.text('Or with a file'),
        isDesktop() ? findsOneWidget : findsNothing,
      );
    },
  );

  Future<AppFakes> start(WidgetTester tester, VaultState state) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = isDesktop()
          ? const Size(1280, 800)
          : const Size(390, 852);
    addTearDown(tester.view.reset);
    final fakes = AppFakes();
    if (state == VaultState.locked) fakes.lockedVault();
    if (state == VaultState.unlocked) fakes.unlock();
    fakes.session.onDisk = state;
    sent(fakes, 'Apple Passwords');
    await tester.pumpWidget(
      MultiProvider(providers: fakes.providers, child: const MainApp()),
    );
    await tester.pumpAndSettle();
    return fakes;
  }

  testWidgets('opens when another app sends its data', variant: platforms, (
    tester,
  ) async {
    final fakes = await start(tester, VaultState.unlocked);
    fakes.exports.offer();
    await tester.pumpAndSettle();
    expect(find.text('Sent straight to Vossken'), findsOneWidget);
    expect(fakes.log.where((call) => call == 'receive'), hasLength(1));

    // Again while the page is open.
    fakes.exports.offer();
    await tester.pumpAndSettle();
    expect(find.byType(ImportForeignScreen), findsOneWidget);
    expect(fakes.log.where((call) => call == 'receive'), hasLength(2));

    await tap(tester, find.text('Import 160 items'));
    await tap(tester, find.text('Open folder'));
    expect(find.byType(ImportForeignScreen), findsNothing);
  });

  testWidgets('keeps an offer until the unlock', variant: platforms, (
    tester,
  ) async {
    final fakes = await start(tester, VaultState.locked);
    fakes.exports.offer();
    await tester.pumpAndSettle();
    expect(find.byType(ImportForeignScreen), findsNothing);
    expect(fakes.log, isNot(contains('receive')));

    await tester.enterText(find.byType(EditableText).first, 'right');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Sent straight to Vossken'), findsOneWidget);
  });

  testWidgets('needs a vault for an offer', variant: platforms, (
    tester,
  ) async {
    final fakes = await start(tester, VaultState.none);
    fakes.exports.offer();
    await tester.pumpAndSettle();
    expect(
      find.textContaining('There is no vault on this device yet.'),
      findsOneWidget,
    );
    expect(fakes.exports.hasOffer, isFalse);
    await tester.pumpAndSettle(const Duration(seconds: 10));
  });

  testWidgets('fits small screens and large text', variant: platforms, (
    tester,
  ) async {
    final fakes = await open(
      tester,
      size: isDesktop() ? const Size(800, 600) : const Size(320, 568),
      textScale: 2,
      canReceive: true,
    );
    csv(fakes);
    for (final name in [
      'Safari',
      'Apple Passwords',
      'Google Password Manager',
    ]) {
      await tap(tester, find.text(name));
      if (isDesktop()) {
        await tap(tester, find.text('Import from another app').first);
      } else {
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }
    }
    await tap(tester, find.text('CSV file'));
    await tap(tester, find.text('Choose file'));
    await tap(tester, find.text('Continue'));
    await tap(tester, find.text('Import 4 items'));
    expect(find.text('Import done'), findsOneWidget);
  });

  for (final (height, scale) in [(640.0, 1.0), (480.0, 1.0), (480.0, 2.0)]) {
    testWidgets(
      'keeps the column menu inside a window of $height at $scale× text',
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      (tester) async {
        final fakes = await open(tester, size: Size(1280, height));
        csv(fakes);
        await tap(tester, find.text('CSV file'));
        await tap(tester, find.text('Choose file'));
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        await tester.pumpAndSettle();
        final rows = find.byType(ColumnRowDesktop);
        final position = tester
            .state<ScrollableState>(
              find.ancestor(of: rows.first, matching: find.byType(Scrollable)),
            )
            .position;
        final above = <bool>{};
        for (var index = 0; index < rows.evaluate().length; index++) {
          for (final alignment in [0.0, 0.5, 1.0]) {
            await position.ensureVisible(
              tester.renderObject(rows.at(index)),
              alignment: alignment,
            );
            await tester.pumpAndSettle();
            final row = tester.getRect(rows.at(index));
            await tester.tap(rows.at(index));
            await tester.pumpAndSettle();
            final menu = tester.getRect(
              find
                  .ancestor(
                    of: find.byType(ShadContextMenuItem).first,
                    matching: find.byType(ShadDecorator),
                  )
                  .last,
            );
            final place = 'row $index at $alignment: $row, menu $menu';
            expect(menu.top, greaterThanOrEqualTo(0), reason: place);
            expect(menu.bottom, lessThanOrEqualTo(height), reason: place);
            expect(menu.right, moreOrLessEquals(row.right), reason: place);
            expect(menu.overlaps(row), isFalse, reason: place);
            above.add(menu.top < row.top);

            final last = find.text('Don’t import').last;
            await tester.ensureVisible(last);
            await tester.pumpAndSettle();
            await tester.tap(last);
            await tester.pumpAndSettle();
            expect(find.byType(ShadContextMenuItem), findsNothing);
          }
        }
        expect(above, contains(true));
      },
    );
  }
}
