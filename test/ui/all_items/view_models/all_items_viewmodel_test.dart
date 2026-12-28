import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/item/item_sort.dart';
import 'package:vossken_app/domain/models/settings/settings.dart';
import 'package:vossken_app/ui/all_items/view_models/all_items_viewmodel.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';
import '../../../../testing/item_samples.dart';

void main() {
  late AppFakes fakes;

  setUp(() {
    fakes = AppFakes()..unlock();
    fakes.items.folderPaths['work'] = ['Work'];
    fakes.items.seed([
      ItemSamples.item(const [], id: 'a', name: 'Apple ID'),
      ItemSamples.item(const [], id: 'm', name: 'Mail', folderId: 'work'),
    ]);
  });

  Future<AllItemsViewModel> open() async {
    final viewModel = fakes.allItems();
    addTearDown(viewModel.dispose);
    await pumpEventQueue();
    return viewModel;
  }

  List<String> names(AllItemsViewModel viewModel) => [
    for (final entry in viewModel.entries) entry.item.name,
  ];

  test('lists the items of every folder and follows changes', () async {
    final viewModel = fakes.allItems();
    addTearDown(viewModel.dispose);
    expect(viewModel.loaded, isFalse);
    // Also while it is still loading.
    fakes.items.seed([ItemSamples.item(const [], id: 'w', name: 'Wi-Fi')]);
    await pumpEventQueue();
    expect(viewModel.loaded, isTrue);
    expect(names(viewModel), ['Apple ID', 'Mail', 'Wi-Fi']);
    expect(viewModel.entries[1].folderPath, ['Work']);
    expect(viewModel.summaryOf('m')?.name, 'Mail');
    expect(viewModel.summaryOf('gone'), isNull);

    fakes.items.seed([ItemSamples.item(const [], id: 'b', name: 'Bike')]);
    await pumpEventQueue();
    expect(names(viewModel), ['Apple ID', 'Bike', 'Mail', 'Wi-Fi']);
  });

  test('sorts and remembers the order', () async {
    final viewModel = await open();
    fakes.log.clear();
    await viewModel.setSort(ItemSort.name);
    expect(fakes.log, isEmpty);

    await viewModel.setSort(ItemSort.recentlyChanged);
    await pumpEventQueue();
    expect(viewModel.sort, ItemSort.recentlyChanged);
    expect(names(viewModel), ['Mail', 'Apple ID']);
    expect(fakes.settings.settings.itemSort, ItemSort.recentlyChanged);
  });

  test('starts with the saved order', () async {
    fakes.settings.settings = const Settings(itemSort: ItemSort.folder);
    final viewModel = await open();
    expect(viewModel.sort, ItemSort.folder);
    expect(names(viewModel), ['Mail', 'Apple ID']);
  });

  test('reports a failed load and tries again', () async {
    fakes.items.failNext['listAllItems'] = const VosskenException(
      VosskenError.internal,
      'Test',
    );
    final viewModel = await open();
    expect(viewModel.load.result, isA<Error<void>>());
    expect(viewModel.loaded, isFalse);
    await viewModel.load.execute();
    expect(viewModel.entries, hasLength(2));
  });

  test('stays quiet after it was closed', () async {
    fakes.allItems().dispose();
    await fakes.settings.setItemSort(ItemSort.folder);
    fakes.items.seed([ItemSamples.item(const [], id: 'x', name: 'X')]);
    await pumpEventQueue();
  });
}
