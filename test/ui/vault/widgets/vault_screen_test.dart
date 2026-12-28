import 'dart:ui' show Tristate;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/item/vault_item.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/main.dart';
import 'package:vossken_app/ui/unlock/widgets/unlock_screen.dart';
import 'package:vossken_app/ui/vault/widgets/vault_screen.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';

/// Runs the whole app, so the main navigation is part of it.
void main() {
  const desktop = Size(1280, 760);
  const smallWindow = Size(640, 480);
  const phone = Size(390, 800);
  const smallPhone = Size(320, 568);
  const phones = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
  });
  final onDesktop = TargetPlatformVariant.only(TargetPlatform.macOS);
  const platforms = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  });
  bool isDesktop() => defaultTargetPlatform == TargetPlatform.macOS;

  VaultItem item(String name, {String? folderId, bool unsupported = false}) =>
      VaultItem(
        id: name,
        rev: '1',
        name: unsupported ? '' : name,
        folderId: folderId,
        createdAt: null,
        unsupported: unsupported,
        fields: const [],
      );

  Future<String> addFolder(
    AppFakes fakes,
    String name, [
    String? parentId,
  ]) async => switch (await fakes.folders.add(name, parentId)) {
    Ok(:final value) => value,
    Error(:final error) => throw error,
  };

  Future<void> fill(AppFakes fakes) async {
    final work = await addFolder(fakes, 'Work');
    final servers = await addFolder(fakes, 'Servers', work);
    fakes.folders.itemCounts.addAll({work: 1, servers: 1});
    fakes.items.seed([
      item('Wi-Fi'),
      item('Mail', folderId: work),
      item('Root login', folderId: servers),
    ]);
  }

  Future<AppFakes> pump(
    WidgetTester tester, {
    Size? size,
    double textScale = 1,
    Future<void> Function(AppFakes fakes)? prepare,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size ?? (isDesktop() ? desktop : phone);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final fakes = AppFakes()..unlock();
    fakes.session.onDisk = VaultState.unlocked;
    await prepare?.call(fakes);
    await tester.pumpWidget(
      MultiProvider(providers: fakes.providers, child: const MainApp()),
    );
    await tester.pumpAndSettle();
    expect(find.byType(VaultScreen), findsOneWidget);
    return fakes;
  }

  testWidgets('shows the empty vault', variant: platforms, (tester) async {
    await pump(tester);
    expect(find.text('Your vault is empty'), findsOneWidget);
    expect(find.text('Import from another app'), findsOneWidget);
  });

  testWidgets('lists folders and items', variant: phones, (tester) async {
    await pump(tester, prepare: fill);
    expect(find.text('3 items'), findsOneWidget);
    expect(find.text('Work'), findsOneWidget);
    expect(find.text('1 folder · 1 item'), findsOneWidget);
    expect(find.text('Wi-Fi'), findsOneWidget);
    expect(find.text('Mail'), findsNothing);
  });

  testWidgets('shows new entries right away', variant: platforms, (
    tester,
  ) async {
    final fakes = await pump(tester);
    fakes.items.seed([item('Wi-Fi')]);
    await tester.pumpAndSettle();
    expect(find.text('Wi-Fi'), findsOneWidget);
    expect(find.text('Your vault is empty'), findsNothing);
  });

  testWidgets('explains an item from a newer version', variant: platforms, (
    tester,
  ) async {
    await pump(
      tester,
      prepare: (fakes) async =>
          fakes.items.seed([item('x', unsupported: true)]),
    );
    expect(find.text('Unknown item'), findsOneWidget);
    expect(find.text('Update Vossken to open it'), findsOneWidget);
  });

  testWidgets('offers another try when loading fails', variant: platforms, (
    tester,
  ) async {
    await pump(
      tester,
      prepare: (fakes) async => fakes.items.failNext['listItems'] =
          const VosskenException(VosskenError.internal, 'Test'),
    );
    expect(find.text('Your vault is empty'), findsNothing);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Your vault is empty'), findsOneWidget);
  });

  testWidgets('dismisses the notice about damaged data', variant: platforms, (
    tester,
  ) async {
    await pump(
      tester,
      prepare: (fakes) async => fakes.session.damaged = ['a', 'b'],
    );
    final notice = find.textContaining('2 entries in your vault are damaged');
    expect(notice, findsOneWidget);
    await tester.tap(
      isDesktop() ? find.bySemanticsLabel('Dismiss') : find.text('Dismiss'),
    );
    await tester.pumpAndSettle();
    expect(notice, findsNothing);
  });

  testWidgets('opens the menu for new entries', variant: platforms, (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(
      defaultTargetPlatform == TargetPlatform.iOS
          ? find.bySemanticsLabel('New')
          : find.text('New'),
    );
    await tester.pumpAndSettle();
    expect(find.text('New item'), findsOneWidget);
    expect(find.text('New folder'), findsOneWidget);
    await tester.tapAt(const Offset(10, 60));
    await tester.pumpAndSettle();
    expect(find.text('New item'), findsNothing);
  });

  testWidgets('switches sections and locks', variant: platforms, (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('Generator'));
    await tester.pumpAndSettle();
    expect(find.byType(VaultScreen), findsNothing);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lock vault now'));
    await tester.pumpAndSettle();
    expect(find.byType(UnlockScreen), findsOneWidget);
  });

  testWidgets(
    'goes back to the vault before leaving the app',
    variant: TargetPlatformVariant.only(TargetPlatform.android),
    (tester) async {
      await pump(tester);
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pumpAndSettle();
      expect(find.byType(VaultScreen), findsOneWidget);
    },
  );

  testWidgets('opens folders in the sidebar', variant: onDesktop, (
    tester,
  ) async {
    await pump(tester, prepare: fill);
    expect(find.text('1 folder · 1 item'), findsNWidgets(2));
    expect(find.text('Servers'), findsNothing);

    await tester.tap(find.bySemanticsLabel('Expand Work'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Servers'));
    await tester.pumpAndSettle();
    expect(find.text('Root login'), findsOneWidget);
    // In the sidebar and as the title.
    expect(find.text('Servers'), findsNWidgets(2));
    expect(find.text('1 item'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vault'));
    await tester.pumpAndSettle();
    expect(find.text('Wi-Fi'), findsOneWidget);
  });

  testWidgets('tells which folder is selected', variant: onDesktop, (
    tester,
  ) async {
    await pump(tester, prepare: fill);
    await tester.tap(find.text('Work').first);
    await tester.pumpAndSettle();
    final node = tester.getSemantics(find.text('Work').first);
    expect(node.flagsCollection.isSelected, Tristate.isTrue);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('fits small windows at text size $scale', variant: platforms, (
      tester,
    ) async {
      final size = isDesktop() ? smallWindow : smallPhone;
      final fakes = await pump(tester, size: size, textScale: scale);
      expect(tester.takeException(), isNull);
      await fill(fakes);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
