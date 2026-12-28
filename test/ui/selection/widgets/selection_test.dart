import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoNavigationBarBackButton, CupertinoSearchTextField;
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Checkbox, TextField;
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show ShadInput;
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/main.dart';
import 'package:vossken_app/ui/core/ui/ios/checkbox_ios.dart';
import 'package:vossken_app/ui/core/ui/ios/icon_list_tile_ios.dart';
import 'package:vossken_app/ui/core/ui/letters_or_icon.dart';
import 'package:vossken_app/ui/folder/widgets/folder_screen.dart';
import 'package:vossken_app/ui/item_details/widgets/item_details_screen.dart';
import 'package:vossken_app/ui/selection/widgets/desktop/move_dialog_desktop.dart';
import 'package:vossken_app/ui/selection/widgets/move_screen.dart';
import 'package:vossken_app/ui/vault/widgets/desktop/entry_row_desktop.dart';
import 'package:vossken_app/ui/vault/widgets/vault_screen.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';
import '../../../../testing/item_samples.dart';

/// Runs the whole app, so the bars around the lists are part of it.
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
  final onAndroid = TargetPlatformVariant.only(TargetPlatform.android);
  final onDesktop = TargetPlatformVariant.only(TargetPlatform.macOS);
  bool isDesktop() => defaultTargetPlatform == TargetPlatform.macOS;
  bool isIos() => defaultTargetPlatform == TargetPlatform.iOS;

  T ok<T>(Result<T> result) => switch (result) {
    Ok(:final value) => value,
    Error(:final error) => throw error,
  };

  late AppFakes fakes;
  late String work;
  late String servers;
  late String staging;

  Future<void> pump(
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
    fakes = AppFakes()..unlock();
    fakes.session.onDisk = VaultState.unlocked;
    work = ok(await fakes.folders.add('Work', null));
    servers = ok(await fakes.folders.add('Servers', work));
    staging = ok(await fakes.folders.add('Staging', servers));
    fakes.items.folderPaths.addAll({
      servers: ['Work', 'Servers'],
      staging: ['Work', 'Servers', 'Staging'],
    });
    fakes.items.seed([
      ItemSamples.item(const [], id: 'key', name: 'Key', folderId: servers),
      ItemSamples.item(const [], id: 'root', name: 'Root', folderId: servers),
      ItemSamples.item(const [], id: 'deep', name: 'Deep', folderId: staging),
    ]);
    await tester.pumpWidget(
      MultiProvider(providers: fakes.providers, child: const MainApp()),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> openServers(WidgetTester tester) async {
    await tap(tester, find.text('Work').last);
    await tap(tester, find.text('Servers').last);
  }

  Finder button(String label) =>
      defaultTargetPlatform == TargetPlatform.android
      ? find.byTooltip(label)
      : find.text(label);

  Future<void> openMenu(WidgetTester tester, String entry) async {
    await tap(
      tester,
      defaultTargetPlatform == TargetPlatform.android
          ? find.byTooltip('More').last
          : find.bySemanticsLabel('More').last,
    );
    await tap(tester, find.text(entry).last);
  }

  Future<void> commandTap(WidgetTester tester, Finder finder) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tap(tester, finder);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
  }

  /// Selects the folder and one item in Servers.
  Future<void> selectTwo(WidgetTester tester) async {
    await openServers(tester);
    if (isDesktop()) {
      await commandTap(tester, find.text('Staging').last);
      await commandTap(tester, find.text('Key'));
    } else {
      await openMenu(tester, 'Select');
      expect(find.text('Nothing selected'), findsOneWidget);
      await tap(tester, find.text('Staging'));
      await tap(tester, find.text('Key'));
    }
    expect(find.text('2 selected'), findsOneWidget);
  }

  Finder picker() => find.byType(isDesktop() ? MoveDialogDesktop : MoveScreen);

  Finder inPicker(String text) =>
      find.descendant(of: picker(), matching: find.text(text));

  /// Opens the folder around the open one, which is called [name].
  Future<void> goUp(WidgetTester tester, String name) => tap(
    tester,
    isDesktop()
        ? inPicker(name)
        : isIos()
        ? find.descendant(
            of: picker(),
            matching: find.byType(CupertinoNavigationBarBackButton),
          )
        : find.byTooltip('Back'),
  );

  Future<String?> folderOf(String id) async =>
      ok(await fakes.items.get(id)).folderId;

  Future<String?> parentOf(String id) async =>
      ok(await fakes.folders.tree()).byId(id)?.parentId;

  testWidgets('moves a selection and opens where it is', variant: platforms, (
    tester,
  ) async {
    await pump(tester);
    await selectTwo(tester);
    await tap(tester, button(isDesktop() ? 'Move to…' : 'Move'));
    expect(inPicker('Move 2 selected'), findsOneWidget);
    expect(inPicker('Already in this folder'), findsOneWidget);
    expect(inPicker('Selected'), findsOneWidget);

    // Nothing happens here yet.
    await tester.tap(inPicker('Move here'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(picker(), findsOneWidget);

    await goUp(tester, 'Work');
    expect(inPicker('Current location'), findsOneWidget);
    await tap(tester, inPicker('Move here'));
    expect(picker(), findsNothing);
    expect(find.text('2 selected'), findsNothing);
    expect(await folderOf('key'), work);
    expect(await parentOf(staging), work);

    expect(find.text('Moved 1 folder and 1 item to Work'), findsOneWidget);
    await tap(tester, find.text('Open'));
    expect(find.text('Moved 1 folder and 1 item to Work'), findsNothing);
    expect(find.text('Key'), findsOneWidget);
    expect(find.text('Root'), findsNothing);
  });

  testWidgets('the message goes away by itself', variant: platforms, (
    tester,
  ) async {
    await pump(tester);
    await selectTwo(tester);
    await tap(tester, button(isDesktop() ? 'Move to…' : 'Move'));
    await goUp(tester, 'Work');
    await tap(tester, inPicker('Move here'));
    expect(find.textContaining('Moved'), findsOneWidget);
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    expect(find.textContaining('Moved'), findsNothing);
  });

  testWidgets(
    'the message is gone when the vault is locked',
    (tester) async {
      await pump(tester);
      await selectTwo(tester);
      await tap(tester, button(isDesktop() ? 'Move to…' : 'Move'));
      await tester.enterText(
        find.byType(
          isDesktop()
              ? ShadInput
              : isIos()
              ? CupertinoSearchTextField
              : TextField,
        ),
        'work',
      );
      await tester.pumpAndSettle();
      await tap(tester, inPicker('Work').first);
      await tap(tester, inPicker('Move here'));
      expect(find.textContaining('Moved'), findsOneWidget);
      await fakes.session.lock();
      await tester.pumpAndSettle();
      expect(find.textContaining('Moved'), findsNothing);
      expect(find.byType(VaultScreen), findsNothing);
    },
    variant: TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.macOS}),
  );

  testWidgets('searches for a folder', variant: platforms, (tester) async {
    await pump(tester);
    await selectTwo(tester);
    await tap(tester, button(isDesktop() ? 'Move to…' : 'Move'));
    if (defaultTargetPlatform == TargetPlatform.android) {
      await tap(tester, find.byTooltip('Search folders'));
    }
    final field = find.byType(
      isDesktop()
          ? ShadInput
          : isIos()
          ? CupertinoSearchTextField
          : TextField,
    );
    await tester.enterText(field, 'sta');
    await tester.pumpAndSettle();
    expect(inPicker('No results for “sta”'), findsOneWidget);
    await tester.enterText(field, 'wor');
    await tester.pumpAndSettle();
    // On iOS the back button has the name too.
    await tap(tester, inPicker('Work').first);
    await tap(tester, inPicker('Move here'));
    expect(await folderOf('key'), work);
  });

  testWidgets('says when a folder name is taken', variant: platforms, (
    tester,
  ) async {
    await pump(tester);
    ok(await fakes.folders.add('Staging', null));
    await tester.pumpAndSettle();
    await openServers(tester);
    await tap(tester, find.text('Staging').last);
    await openMenu(tester, isDesktop() ? 'Move to…' : 'Move');
    expect(inPicker('Move “Staging”'), findsOneWidget);
    expect(inPicker('Already in this folder'), findsOneWidget);
    await goUp(tester, 'Work');
    await goUp(tester, 'Vault');
    expect(inPicker('“Staging” already exists here'), findsOneWidget);
    await tester.tap(inPicker('Move here'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(await parentOf(staging), servers);
  });

  testWidgets('asks before deleting a selection', variant: platforms, (
    tester,
  ) async {
    await pump(tester);
    await selectTwo(tester);
    Future<void> delete() =>
        tap(tester, button(isDesktop() ? 'Delete…' : 'Delete'));
    final title = find.text('Delete 2 selected and everything inside?');

    await delete();
    expect(title, findsOneWidget);
    await tap(tester, find.text('Cancel').last);
    expect(find.text('2 selected'), findsOneWidget);

    await delete();
    await tap(
      tester,
      find.text(isDesktop() ? 'Delete 1 folder and 2 items' : 'Delete all'),
    );
    expect(title, findsNothing);
    expect(find.text('2 selected'), findsNothing);
    expect(find.text('Root'), findsOneWidget);
    expect(find.text('Key'), findsNothing);
    expect(ok(await fakes.items.get('root')).name, 'Root');
    expect(await fakes.items.get('deep'), isA<Error<Object?>>());
  });

  testWidgets('keeps the selection when a delete fails', variant: platforms, (
    tester,
  ) async {
    await pump(tester);
    await selectTwo(tester);
    fakes.items.failNext['previewDelete'] = const VosskenException(
      VosskenError.conflict,
      'Test',
    );
    await tap(tester, button(isDesktop() ? 'Delete…' : 'Delete'));
    expect(find.textContaining('changed'), findsOneWidget);
    if (isIos()) await tap(tester, find.text('OK'));
    expect(find.text('2 selected'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets('the check mark keeps its distance from the letters', (
    tester,
  ) async {
    await pump(tester);
    await openServers(tester);
    await tester.longPress(find.text('Key'));
    await tester.pumpAndSettle();
    final row = find.ancestor(
      of: find.text('Key'),
      matching: find.byType(IconListTileIos),
    );
    final mark = tester.getCenter(
      find.descendant(of: row, matching: find.byType(CheckboxIos)),
    );
    final circle = tester.getCenter(
      find.descendant(of: row, matching: find.byType(LettersOrIcon)),
    );
    // Between the edges of the two circles.
    expect(circle.dx - 18 - (mark.dx + 11), greaterThanOrEqualTo(12));
    expect(mark.dx - 11 - tester.getTopLeft(row).dx, 16);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('a screen reader reads what can be used while selecting', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);
    await openServers(tester);
    final tab = find.semantics.byLabel(RegExp('^Generator'));
    expect(tab, findsOneWidget);
    await tester.longPress(find.text('Key'));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('Key')),
      isSemantics(isChecked: true, isEnabled: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.text('Root')),
      isSemantics(isChecked: false, isEnabled: true, hasTapAction: true),
    );
    // On Android the tabs stay visible.
    expect(tab, isIos() ? findsNothing : findsOneWidget);
    await tap(tester, button('Cancel'));
    expect(tab, findsOneWidget);

    // Nothing is left behind when the vault locks.
    await tester.longPress(find.text('Key'));
    await tester.pumpAndSettle();
    await fakes.session.lock();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('1 selected'), findsNothing);
    semantics.dispose();
  }, variant: phones);

  // The iOS engine loses all labels when a page keeps an empty overlay.
  testWidgets('only has a toolbar in the overlay while selecting', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    int overlays() {
      var count = 0;
      bool visit(SemanticsNode node) {
        if (node.traversalChildIdentifier != null) count++;
        node.visitChildren(visit);
        return true;
      }

      final view = tester.binding.renderViews.single;
      visit(view.owner!.semanticsOwner!.rootSemanticsNode!);
      return count;
    }

    await pump(tester);
    expect(overlays(), 0);
    await openServers(tester);
    expect(overlays(), 0);
    await tester.longPress(find.text('Key'));
    await tester.pumpAndSettle();
    expect(overlays(), 1);
    expect(find.bySemanticsLabel('Delete'), findsOneWidget);
    await tap(tester, find.text('Cancel'));
    expect(overlays(), 0);
    semantics.dispose();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('rows keep their place while selecting', variant: phones, (
    tester,
  ) async {
    await pump(tester);
    await openServers(tester);
    final before = tester.getCenter(find.text('Root')).dy;
    await tester.longPress(find.text('Key'));
    await tester.pumpAndSettle();
    expect(tester.getCenter(find.text('Root')).dy, before);
  });

  testWidgets('the message leaves room for the new button', (tester) async {
    await pump(tester);
    await openServers(tester);
    await tester.longPress(find.text('Key'));
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Move'));
    await goUp(tester, 'Work');
    await tap(tester, inPicker('Move here'));
    expect(find.text('Moved 1 item to Work'), findsOneWidget);
    expect(find.text('New').hitTestable(), findsOneWidget);
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
  }, variant: onAndroid);

  testWidgets('selects all and goes back to the list', variant: phones, (
    tester,
  ) async {
    await pump(tester);
    await openServers(tester);
    await tester.longPress(find.text('Key'));
    await tester.pumpAndSettle();
    expect(find.text('1 selected'), findsOneWidget);
    await tap(tester, button('Select all'));
    expect(find.text('3 selected'), findsOneWidget);
    await tap(tester, button('Deselect all'));
    expect(find.text('Nothing selected'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Nothing selected'), findsNothing);
    expect(find.byType(FolderScreen), findsOneWidget);
  });

  testWidgets('selects in the vault, but not All items', variant: phones, (
    tester,
  ) async {
    await pump(tester);
    await tester.longPress(find.text('Work'));
    await tester.pumpAndSettle();
    expect(find.text('1 selected'), findsOneWidget);
    await tester.tap(find.text('All items'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('1 selected'), findsOneWidget);
    await tap(tester, button('Cancel'));
    expect(find.text('1 selected'), findsNothing);
    expect(find.text('Generator').hitTestable(), findsOneWidget);
  });

  testWidgets('moves items from several folders', variant: platforms, (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, find.text('All items').first);
    if (isDesktop()) {
      await commandTap(tester, find.text('Key'));
      await commandTap(tester, find.text('Deep'));
    } else {
      await tester.longPress(find.text('Key'));
      await tester.pumpAndSettle();
      await tap(tester, find.text('Deep'));
    }
    await tap(tester, button(isDesktop() ? 'Move to…' : 'Move'));
    await tap(tester, inPicker('Work'));
    await tap(tester, inPicker('Move here'));
    expect(find.text('Moved 2 items to Work'), findsOneWidget);
    expect(await folderOf('key'), work);
    expect(await folderOf('deep'), work);
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
  });

  testWidgets('moves the open item', variant: platforms, (tester) async {
    await pump(tester);
    await openServers(tester);
    await tap(tester, find.text('Key'));
    await openMenu(tester, isDesktop() ? 'Move to…' : 'Move');
    expect(inPicker('Move “Key”'), findsOneWidget);
    await goUp(tester, 'Work');
    await tap(tester, inPicker('Move here'));
    expect(await folderOf('key'), work);
    if (!isDesktop()) expect(find.byType(ItemDetailsScreen), findsOneWidget);
    await tap(tester, find.text('Open'));
    expect(find.byType(ItemDetailsScreen), findsNothing);
    expect(find.text('Key'), findsOneWidget);
  });

  testWidgets('opens the folder from another folder', variant: onAndroid, (
    tester,
  ) async {
    await pump(tester);
    await openServers(tester);
    for (final (item, back) in [('Key', 1), ('Key', 0)]) {
      await tester.longPress(find.text(item));
      await tester.pumpAndSettle();
      await tap(tester, find.byTooltip('Move'));
      for (var i = 0; i < back; i++) {
        await tap(tester, find.byTooltip('Back'));
      }
      if (back == 0) await tap(tester, inPicker('Servers'));
      await tap(tester, inPicker('Move here'));
      await tap(tester, find.text('Open'));
    }
    final screen = tester.widget<FolderScreen>(find.byType(FolderScreen));
    expect(screen.viewModel.folderId, servers);
    expect(find.byType(Checkbox), findsNothing);
    expect(find.text('Key'), findsOneWidget);
  });

  testWidgets('selects with the keyboard and the mouse', variant: onDesktop, (
    tester,
  ) async {
    await pump(tester);
    await openServers(tester);
    int checked() => tester
        .widgetList<EntryRowDesktop>(find.byType(EntryRowDesktop))
        .where((row) => row.checked)
        .length;

    await tap(tester, find.text('Key'));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tap(tester, find.text('Root'));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(find.text('2 selected'), findsOneWidget);
    expect(find.text('2 items in Servers'), findsOneWidget);
    expect(checked(), 2);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pumpAndSettle();
    expect(find.text('1 folder and 2 items in Servers'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(checked(), 0);
    expect(find.text('3 selected'), findsNothing);

    await tester.tap(
      find.text('Root'),
      buttons: kSecondaryButton,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(find.text('Delete 1 selected…'), findsOneWidget);
    await tap(tester, find.text('Move 1 selected to…'));
    expect(inPicker('Move “Root”'), findsOneWidget);
    await tap(tester, inPicker('Cancel'));
    expect(find.text('1 selected'), findsOneWidget);

    // A plain click opens again.
    await tap(tester, find.text('Key'));
    expect(find.text('1 selected'), findsNothing);
  });

  testWidgets('selects all items with the keyboard', variant: onDesktop, (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, find.text('All items'));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pumpAndSettle();
    expect(find.text('3 selected'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('3 selected'), findsNothing);
  });

  testWidgets('leaves the list alone while editing', variant: onDesktop, (
    tester,
  ) async {
    await pump(tester);
    await openServers(tester);
    await tap(tester, find.text('Key'));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyE);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pumpAndSettle();
    expect(find.textContaining('selected'), findsNothing);
    await tester.tap(
      find.text('Root'),
      buttons: kSecondaryButton,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('selected'), findsNothing);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('fits small windows at text size $scale', (tester) async {
      await pump(
        tester,
        size: isDesktop() ? const Size(960, 480) : const Size(320, 568),
        textScale: scale,
      );
      if (isDesktop()) {
        await commandTap(tester, find.text('Work').last);
      } else {
        await tester.ensureVisible(find.text('Work'));
        await tester.pumpAndSettle();
        await tester.longPress(find.text('Work'));
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
      final delete = button(isDesktop() ? 'Delete…' : 'Delete');
      if (isDesktop()) await tester.ensureVisible(delete);
      await tap(tester, delete);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Cancel').last);
      await tap(tester, find.text('Cancel').last);
      final move = button(isDesktop() ? 'Move to…' : 'Move');
      if (isDesktop()) await tester.ensureVisible(move);
      await tap(tester, move);
      expect(picker(), findsOneWidget);
      expect(tester.takeException(), isNull);
    }, variant: platforms);
  }
}
