import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/item/search_result.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/main.dart';
import 'package:vossken_app/ui/item_details/widgets/desktop/item_details_pane_desktop.dart';
import 'package:vossken_app/ui/item_details/widgets/item_details_screen.dart';
import 'package:vossken_app/ui/search/widgets/desktop/search_dialog_desktop.dart';
import 'package:vossken_app/ui/search/widgets/search_screen.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';
import '../../../../testing/item_samples.dart';

/// Runs the whole app, so opening the search is part of it.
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
  Finder search() => isDesktop()
      ? find.byType(SearchDialogDesktop)
      : find.byType(SearchScreen);
  Finder inSearch(Finder finder) =>
      find.descendant(of: search(), matching: finder);

  Future<AppFakes> pump(
    WidgetTester tester, {
    int items = 2,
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
    final work = switch (await fakes.folders.add('Work', null)) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };
    fakes.items.folderPaths[work] = ['Work'];
    fakes.items.seed([
      ItemSamples.item(const [], id: 'top', name: 'Top network'),
      for (var i = 1; i < items; i++)
        ItemSamples.item(
          const [],
          id: '$i',
          name: 'Worker ${'$i'.padLeft(3, '0')}',
          folderId: work,
        ),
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

  Future<void> open(WidgetTester tester) => tap(
    tester,
    switch (defaultTargetPlatform) {
      TargetPlatform.android => find.byTooltip('Search'),
      TargetPlatform.iOS => find.bySemanticsLabel('Search'),
      _ => find.text('Search'),
    },
  );

  Future<void> type(WidgetTester tester, String query) async {
    await tester.enterText(inSearch(find.byType(EditableText)), query);
    await tester.pumpAndSettle();
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  testWidgets('finds folders and items', variant: platforms, (tester) async {
    await pump(tester);
    await open(tester);
    expect(
      inSearch(find.textContaining('Hidden values are never searched.')),
      findsOneWidget,
    );
    await type(tester, 'work');
    final ios = defaultTargetPlatform == TargetPlatform.iOS;
    expect(find.text(ios ? 'FOLDERS · 1' : 'Folders · 1'), findsOneWidget);
    expect(find.text(ios ? 'ITEMS · 2' : 'Items · 2'), findsOneWidget);
    expect(inSearch(find.text('Top network')), findsOneWidget);
    expect(inSearch(find.text('No folder')), findsOneWidget);

    await type(tester, 'fritzbox');
    expect(find.text('No results for “fritzbox”'), findsOneWidget);
    await type(tester, '');
    expect(find.textContaining('No results'), findsNothing);
  });

  testWidgets('says which field matched', variant: platforms, (tester) async {
    final fakes = await pump(tester);
    fakes.items.fieldMatches
      ..['top'] = const FieldMatch(
        label: 'Notes',
        text: '…Server: fsn1-01',
        hidden: false,
      )
      ..['1'] = const FieldMatch(label: 'Server password', hidden: true);
    await open(tester);
    await type(tester, 'server');
    expect(find.text('Field: Notes · …Server: fsn1-01'), findsOneWidget);
    expect(find.text('Field: Server password'), findsOneWidget);
    await type(tester, 'network');
    expect(find.textContaining('Field: '), findsNothing);
  });

  testWidgets('opens an item and a folder', variant: phones, (tester) async {
    await pump(tester);
    await open(tester);
    await type(tester, 'work');
    await tap(tester, find.text('Worker 001'));
    expect(find.byType(ItemDetailsScreen), findsOneWidget);
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      expect(find.text('Search'), findsOneWidget);
    }
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Worker 001'), findsOneWidget);

    await tap(tester, inSearch(find.text('Work')).first);
    expect(search(), findsNothing);
    expect(find.text('Worker 001'), findsOneWidget);
    expect(find.text('Top network'), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Top network'), findsOneWidget);
  });

  testWidgets('can be limited to the open folder', variant: phones, (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, find.text('Work'));
    await open(tester);
    await type(tester, 'work');
    expect(inSearch(find.text('Worker 001')), findsOneWidget);
    expect(find.text('Top network'), findsNothing);
    await tap(tester, find.text('All folders'));
    expect(find.text('Top network'), findsOneWidget);
    await tap(tester, find.text('In Work'));
    expect(find.text('Top network'), findsNothing);
  });

  testWidgets('clears the text and closes', variant: phones, (tester) async {
    await pump(tester);
    await open(tester);
    expect(find.byTooltip('Clear'), findsNothing);
    await type(tester, 'work');
    if (defaultTargetPlatform == TargetPlatform.android) {
      await tap(tester, find.byTooltip('Clear'));
      expect(find.text('Worker 001'), findsNothing);
      await tap(tester, find.byTooltip('Back'));
    } else {
      await tap(tester, find.text('Cancel'));
    }
    expect(search(), findsNothing);
  });

  testWidgets('works with the keyboard only', variant: onDesktop, (
    tester,
  ) async {
    await pump(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await press(tester, LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    expect(search(), findsOneWidget);

    // Nothing to open yet.
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(search(), findsOneWidget);

    await type(tester, 'work');
    await press(tester, LogicalKeyboardKey.arrowUp);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(search(), findsNothing);
    final details = tester.widget<ItemDetailsPaneDesktop>(
      find.byType(ItemDetailsPaneDesktop),
    );
    expect(details.viewModel.itemId, '1');
    // Its folder is open too.
    expect(find.text('Top network'), findsNothing);
  });

  testWidgets('escape closes it', variant: onDesktop, (tester) async {
    await pump(tester);
    await open(tester);
    await type(tester, 'work');
    await press(tester, LogicalKeyboardKey.escape);
    expect(search(), findsNothing);
  });

  testWidgets('opens a folder from another section', variant: onDesktop, (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, find.text('Generator'));
    await open(tester);
    await type(tester, 'work');
    await tap(tester, inSearch(find.text('Work')).first);
    expect(search(), findsNothing);
    expect(find.text('Worker 001'), findsOneWidget);
    expect(find.text('Top network'), findsNothing);
  });

  testWidgets('asks before it leaves a changed item', variant: onDesktop, (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, find.text('New'));
    await tap(tester, find.text('New item'));
    await tester.enterText(find.byType(EditableText).first, 'Typed');
    await tester.pumpAndSettle();
    await open(tester);
    await type(tester, 'worker');
    await tap(tester, inSearch(find.text('Worker 001')));
    expect(find.byType(ItemDetailsPaneDesktop), findsNothing);
    await tap(tester, find.text('Keep editing'));
    expect(find.text('Typed'), findsOneWidget);
    expect(find.byType(ItemDetailsPaneDesktop), findsNothing);
  });

  testWidgets('scrolls to the selected result', variant: onDesktop, (
    tester,
  ) async {
    await pump(tester, items: 60);
    await open(tester);
    await type(tester, 'worker');
    for (var i = 0; i < 40; i++) {
      await press(tester, LogicalKeyboardKey.arrowDown);
    }
    final row = tester.getRect(find.text('Worker 041'));
    final list = tester.getRect(inSearch(find.byType(CustomScrollView)));
    expect(row.top, greaterThan(list.top));
    expect(row.bottom, lessThan(list.bottom));
  });

  testWidgets('offers another try', variant: platforms, (tester) async {
    final fakes = await pump(tester);
    await open(tester);
    fakes.items.failNext['searchItems'] = const VosskenException(
      VosskenError.internal,
      'Test',
    );
    await type(tester, 'worker');
    await tap(tester, inSearch(find.text('Try again')));
    expect(inSearch(find.text('Worker 001')), findsOneWidget);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('fits small windows at text size $scale', (tester) async {
      final fakes = await pump(
        tester,
        items: 30,
        size: isDesktop() ? const Size(640, 480) : const Size(320, 568),
        textScale: scale,
      );
      if (!isDesktop()) await tap(tester, find.text('Work'));
      fakes.items.fieldMatches['1'] = const FieldMatch(
        label: 'A label that is rather long',
        text: 'and a value that is long as well',
        hidden: false,
      );
      await open(tester);
      expect(tester.takeException(), isNull);
      await type(tester, 'rather');
      expect(find.textContaining('Field: '), findsOneWidget);
      expect(tester.takeException(), isNull);
      await type(tester, 'work');
      expect(tester.takeException(), isNull);
      await type(tester, 'fritzbox fritzbox fritzbox fritzbox');
      expect(tester.takeException(), isNull);
    }, variant: platforms);
  }
}
