import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/item/item_sort.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/main.dart';
import 'package:vossken_app/ui/all_items/widgets/all_items_screen.dart';
import 'package:vossken_app/ui/item_details/widgets/item_details_screen.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';
import '../../../../testing/item_samples.dart';

/// Runs the whole app, so opening the list is part of it.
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
      for (var i = 0; i < items; i++)
        ItemSamples.item(
          const [],
          id: '$i',
          name: 'Item ${'$i'.padLeft(3, '0')}',
          folderId: i.isEven ? null : work,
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

  Future<void> open(WidgetTester tester) =>
      tap(tester, find.text('All items').first);

  Finder sortButton() => defaultTargetPlatform == TargetPlatform.android
      ? find.byTooltip('Sort')
      : find.bySemanticsLabel('Sort');

  Finder count(String text) => find.textContaining('$text in your vault');

  testWidgets('lists every item with its folder', variant: platforms, (
    tester,
  ) async {
    await pump(tester);
    await open(tester);
    expect(count('2 items'), findsOneWidget);
    expect(find.text('Item 000'), findsOneWidget);
    expect(find.text('No folder'), findsOneWidget);
    expect(find.text('Item 001'), findsOneWidget);
    expect(find.text('Work'), findsNWidgets(isDesktop() ? 2 : 1));
  });

  testWidgets('sorts the list', variant: platforms, (tester) async {
    final fakes = await pump(tester);
    await open(tester);
    double top(String name) => tester.getTopLeft(find.text(name)).dy;
    expect(top('Item 000'), lessThan(top('Item 001')));

    await tap(tester, sortButton());
    expect(find.text('Recently added'), findsOneWidget);
    await tap(tester, find.text('Recently changed'));
    expect(find.text('Recently added'), findsNothing);
    expect(top('Item 000'), greaterThan(top('Item 001')));
    expect(fakes.settings.settings.itemSort, ItemSort.recentlyChanged);
    if (isDesktop()) {
      expect(find.textContaining('· Recently changed'), findsOneWidget);
    }
  });

  testWidgets('opens an item and goes back', variant: phones, (tester) async {
    await pump(tester);
    await open(tester);
    await tap(tester, find.text('Item 001'));
    expect(find.byType(ItemDetailsScreen), findsOneWidget);
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      expect(find.text('All items'), findsOneWidget);
    }
    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.byType(AllItemsScreen), findsOneWidget);
    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.byType(AllItemsScreen), findsNothing);
  });

  testWidgets('shows items and folders in turn', variant: onDesktop, (
    tester,
  ) async {
    await pump(tester);
    await open(tester);
    await tap(tester, find.text('Item 001'));
    expect(find.text('Select an item to see it here.'), findsNothing);

    await tap(tester, find.text('Work').first);
    expect(count('2 items'), findsNothing);
    expect(find.text('Item 001'), findsOneWidget);
    expect(find.text('Item 000'), findsNothing);
    expect(find.text('Select an item to see it here.'), findsOneWidget);
  });

  testWidgets('keeps a new item while the list changes', variant: onDesktop, (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, find.text('Work').first);
    await tap(tester, find.text('New'));
    await tap(tester, find.text('New item'));
    await tester.enterText(find.byType(EditableText).first, 'Typed');
    await open(tester);
    expect(count('2 items'), findsOneWidget);
    expect(find.text('Typed'), findsOneWidget);
  });

  testWidgets('says when there are no items', variant: platforms, (
    tester,
  ) async {
    await pump(tester, items: 0);
    await open(tester);
    expect(
      find.text(isDesktop() ? 'No items yet' : 'No items yet'),
      findsOneWidget,
    );
    expect(sortButton(), findsNothing);
  });

  testWidgets('offers another try when loading fails', variant: platforms, (
    tester,
  ) async {
    final fakes = await pump(tester);
    fakes.items.failNext['listAllItems'] = const VosskenException(
      VosskenError.internal,
      'Test',
    );
    await open(tester);
    expect(count('2 items'), findsNothing);
    await tap(tester, find.text('Try again'));
    expect(count('2 items'), findsOneWidget);
  });

  testWidgets('builds only the rows that are visible', variant: platforms, (
    tester,
  ) async {
    await pump(tester, items: 300);
    await open(tester);
    expect(find.textContaining('Item 0').evaluate().length, lessThan(30));
    final list = tester.getCenter(find.text('Item 003'));
    for (var i = 0; i < 40 && find.text('Item 299').evaluate().isEmpty; i++) {
      await tester.dragFrom(list, const Offset(0, -2000));
      await tester.pumpAndSettle();
    }
    expect(find.text('Item 299'), findsOneWidget);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('fits small windows at text size $scale', (tester) async {
      await pump(
        tester,
        size: isDesktop() ? const Size(640, 480) : const Size(320, 568),
        textScale: scale,
      );
      await open(tester);
      expect(tester.takeException(), isNull);
      await tap(tester, sortButton());
      expect(tester.takeException(), isNull);
    }, variant: platforms);
  }
}
