import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTextField;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TextField;
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show ShadInput;
import 'package:vossken_app/domain/models/folder/folder_tree.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/main.dart';
import 'package:vossken_app/ui/folder/widgets/folder_screen.dart';
import 'package:vossken_app/ui/item_details/widgets/item_details_screen.dart';
import 'package:vossken_app/ui/item_edit/widgets/item_edit_screen.dart';
import 'package:vossken_app/ui/vault/widgets/vault_screen.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';
import '../../../../testing/item_samples.dart';

/// Runs the whole app, so opening folders on top of each other is part of it.
void main() {
  const phones = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
  });
  const platforms = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  });
  final onDesktop = TargetPlatformVariant.only(TargetPlatform.macOS);
  bool isDesktop() => defaultTargetPlatform == TargetPlatform.macOS;
  bool isIos() => defaultTargetPlatform == TargetPlatform.iOS;

  T ok<T>(Result<T> result) => switch (result) {
    Ok(:final value) => value,
    Error(:final error) => throw error,
  };

  late String work;
  late String servers;

  Future<AppFakes> pump(
    WidgetTester tester, {
    Size? size,
    double textScale = 1,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize =
          size ?? (isDesktop() ? const Size(1280, 760) : const Size(390, 800));
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final fakes = AppFakes()..unlock();
    fakes.session.onDisk = VaultState.unlocked;
    work = ok(await fakes.folders.add('Work', null));
    servers = ok(await fakes.folders.add('Servers', work));
    ok(await fakes.folders.add('Staging', servers));
    fakes.folders.itemCounts[servers] = 1;
    fakes.items.seed([
      ItemSamples.item(const [], id: 'a', name: 'Root', folderId: servers),
    ]);
    await tester.pumpWidget(
      MultiProvider(providers: fakes.providers, child: const MainApp()),
    );
    await tester.pumpAndSettle();
    return fakes;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Work, then Servers. On desktop the second is in the list pane.
  Future<void> openServers(WidgetTester tester) async {
    await tap(tester, find.text('Work').last);
    await tap(tester, find.text('Servers').last);
  }

  Future<void> openNew(WidgetTester tester, String entry) async {
    await tap(
      tester,
      isIos() ? find.bySemanticsLabel('New').last : find.text('New').last,
    );
    await tap(tester, find.text(entry));
  }

  Future<void> openMenu(WidgetTester tester, String entry) async {
    await tap(
      tester,
      defaultTargetPlatform == TargetPlatform.android
          ? find.byTooltip('More').last
          : find.bySemanticsLabel('More').last,
    );
    await tap(tester, find.text(isDesktop() ? '$entry…' : entry));
  }

  Finder field() => find.byType(
    isDesktop()
        ? ShadInput
        : isIos()
        ? CupertinoTextField
        : TextField,
  );

  Future<FolderTree> tree(AppFakes fakes) async =>
      ok(await fakes.folders.tree());

  Future<void> swipeBack(WidgetTester tester) async {
    for (final call in [
      const MethodCall('startBackGesture', {
        'touchOffset': [5.0, 300.0],
        'progress': 0.0,
        'swipeEdge': 0,
      }),
      const MethodCall('commitBackGesture'),
    ]) {
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        SystemChannels.backGesture.name,
        SystemChannels.backGesture.codec.encodeMethodCall(call),
        (_) {},
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  testWidgets(
    'a back swipe closes one page at a time',
    variant: TargetPlatformVariant.only(TargetPlatform.android),
    (tester) async {
      await pump(tester);
      await openServers(tester);
      await tap(tester, find.text('Root'));
      expect(find.byType(ItemDetailsScreen), findsOneWidget);

      await swipeBack(tester);
      expect(find.byType(ItemDetailsScreen), findsNothing);
      expect(find.text('Staging'), findsOneWidget);

      await swipeBack(tester);
      expect(find.text('Staging'), findsNothing);
      expect(find.text('Servers'), findsOneWidget);
    },
  );

  testWidgets(
    'a back swipe in another tab leaves the open folder alone',
    variant: TargetPlatformVariant.only(TargetPlatform.android),
    (tester) async {
      await pump(tester);
      await openServers(tester);
      await tap(tester, find.text('Settings'));
      expect(find.text('Staging'), findsNothing);

      // Leads back to the vault first.
      await swipeBack(tester);
      expect(find.text('Staging'), findsOneWidget);
    },
  );

  testWidgets(
    'swiping from the edge closes one page at a time on iPhone',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      await pump(tester);
      await openServers(tester);
      await tap(tester, find.text('Root'));
      expect(find.byType(ItemDetailsScreen), findsOneWidget);

      await tester.dragFrom(const Offset(5, 300), const Offset(350, 0));
      await tester.pumpAndSettle();
      expect(find.byType(ItemDetailsScreen), findsNothing);
      expect(find.text('Staging'), findsOneWidget);
    },
  );

  testWidgets('opens folders in folders and goes back', variant: phones, (
    tester,
  ) async {
    await pump(tester);
    await openServers(tester);
    expect(find.byType(FolderScreen), findsOneWidget);
    expect(find.text('Root'), findsOneWidget);
    expect(find.text('Staging'), findsOneWidget);
    expect(find.text('Generator'), findsOneWidget);

    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Root'), findsNothing);
    expect(find.text('Servers'), findsOneWidget);

    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.byType(FolderScreen), findsNothing);
    expect(find.byType(VaultScreen), findsOneWidget);
  });

  testWidgets('the vault tab leads back to the top', variant: phones, (
    tester,
  ) async {
    await pump(tester);
    await openServers(tester);
    await tap(tester, find.text('Vault').last);
    expect(find.byType(FolderScreen), findsNothing);
  });

  testWidgets('creates a folder at the top level', variant: platforms, (
    tester,
  ) async {
    final fakes = await pump(tester);
    await openNew(tester, 'New folder');
    expect(find.text('At the top level of your vault'), findsOneWidget);
    await tester.enterText(field(), 'Family');
    await tester.pump();
    await tap(tester, find.text('Create').last);
    expect(find.text('At the top level of your vault'), findsNothing);
    expect(find.text('Family'), findsWidgets);
    expect((await tree(fakes)).childrenOf(null), hasLength(2));
  });

  testWidgets('shows a taken name at the field', variant: platforms, (
    tester,
  ) async {
    final fakes = await pump(tester);
    await openServers(tester);
    await openNew(tester, 'New folder');
    expect(find.text('In Work › Servers'), findsOneWidget);
    await tester.enterText(field(), 'staging');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    final error = find.text(
      '“Staging” already exists in this folder. Choose another name.',
    );
    expect(error, findsOneWidget);

    await tester.enterText(field(), 'Backups');
    await tester.pump();
    expect(error, findsNothing);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect((await tree(fakes)).childrenOf(servers), hasLength(2));
    expect(find.text('Backups'), findsWidgets);
  });

  testWidgets('renames the open folder', variant: platforms, (tester) async {
    final fakes = await pump(tester);
    await openServers(tester);
    await openMenu(tester, 'Rename');
    expect(find.text('Rename folder'), findsOneWidget);
    await tester.enterText(field(), 'Hosts');
    await tester.pump();
    await tap(tester, find.text('Save'));
    expect(find.text('Rename folder'), findsNothing);
    expect(find.text('Hosts'), findsWidgets);
    expect((await tree(fakes)).byId(servers)?.name, 'Hosts');
  });

  testWidgets('asks before deleting, then shows the folder around it', (
    tester,
  ) async {
    final fakes = await pump(tester);
    await openServers(tester);
    final title = find.text('Delete “Servers” and everything inside?');

    await openMenu(tester, 'Delete folder');
    expect(title, findsOneWidget);
    expect(find.textContaining('Servers, Staging'), findsOneWidget);
    await tap(tester, find.text('Cancel'));
    expect((await tree(fakes)).folders, hasLength(3));

    await openMenu(tester, 'Delete folder');
    await tap(
      tester,
      find.text(
        isDesktop() ? 'Delete 2 folders and 1 item' : 'Delete all',
      ),
    );
    expect((await tree(fakes)).folders.single.name, 'Work');
    expect(title, findsNothing);
    expect(find.text('Servers'), findsNothing);
    if (isDesktop()) {
      expect(find.text('Work'), findsNWidgets(2));
    } else {
      expect(find.byType(FolderScreen), findsOneWidget);
      expect(find.text('This folder is empty'), findsOneWidget);
    }
  }, variant: platforms);

  testWidgets('closes every page of a deleted folder', variant: phones, (
    tester,
  ) async {
    final fakes = await pump(tester);
    await openServers(tester);
    await fakes.folders.delete(work);
    await tester.pumpAndSettle();
    expect(find.byType(FolderScreen), findsNothing);
    expect(find.byType(VaultScreen), findsOneWidget);
  });

  testWidgets('adds an item to the open folder', variant: phones, (
    tester,
  ) async {
    await pump(tester);
    await openServers(tester);
    await openNew(tester, 'New item');
    final screen = tester.widget<ItemEditScreen>(find.byType(ItemEditScreen));
    expect(screen.viewModel.folderId, servers);
    expect(find.textContaining('Work › Servers'), findsOneWidget);
  });

  testWidgets('leaves the path to the sidebar', variant: onDesktop, (
    tester,
  ) async {
    await pump(tester);
    await openServers(tester);
    await tap(tester, find.text('Staging').last);
    expect(find.textContaining('›'), findsNothing);
  });

  testWidgets('renames with F2', variant: onDesktop, (tester) async {
    await pump(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.f2);
    await tester.pumpAndSettle();
    expect(find.text('Rename folder'), findsNothing);

    await tap(tester, find.text('Work').last);
    await tester.sendKeyEvent(LogicalKeyboardKey.f2);
    await tester.pumpAndSettle();
    expect(find.text('Rename folder'), findsOneWidget);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('fits small windows at text size $scale', (tester) async {
      await pump(
        tester,
        size: isDesktop() ? const Size(640, 480) : const Size(320, 568),
        textScale: scale,
      );
      final folder = find.text('Work').last;
      await tester.ensureVisible(folder);
      await tap(tester, folder);
      expect(tester.takeException(), isNull);
      await openMenu(tester, 'Rename');
      expect(tester.takeException(), isNull);
      await tap(tester, find.text('Cancel'));
      await openMenu(tester, 'Delete folder');
      expect(tester.takeException(), isNull);
    }, variant: platforms);
  }
}
