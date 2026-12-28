import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/folder/selection_counts.dart';
import 'package:vossken_app/ui/selection/view_models/selection_delete_viewmodel.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';
import '../../../../testing/item_samples.dart';

void main() {
  late AppFakes fakes;
  late SelectionDeleteViewModel viewModel;
  late String work;

  T ok<T>(Result<T>? result) => switch (result) {
    Ok(:final value) => value,
    Error(:final error) => throw error,
    null => throw StateError('No result'),
  };

  Future<List<String>> itemIds() async => [
    for (final folderId in [work, null])
      for (final item in ok(await fakes.items.list(folderId))) item.id,
  ];

  setUp(() async {
    fakes = AppFakes()..unlock();
    work = ok(await fakes.folders.add('Work', null));
    fakes.items.seed([
      ItemSamples.item(const [], id: 'a', name: 'Root', folderId: work),
      ItemSamples.item(const [], id: 'b', name: 'Wi-Fi'),
      ItemSamples.item(const [], id: 'c', name: 'Mail'),
    ]);
    viewModel = SelectionDeleteViewModel(itemRepository: fakes.items);
    addTearDown(viewModel.dispose);
  });

  test('looks at what is inside without deleting it', () async {
    await viewModel.check.execute([work, 'b']);
    final counts = ok<SelectionCounts>(viewModel.check.result);
    expect(counts.folderNames, ['Work']);
    expect(counts.items, 2);
    expect(counts.itemsInside, 1);
    expect(await itemIds(), hasLength(3));
  });

  test('deletes folders with everything inside', () async {
    await viewModel.delete.execute([work, 'b']);
    expect(ok<SelectionCounts>(viewModel.delete.result).items, 2);
    expect(await itemIds(), ['c']);
    expect(ok(await fakes.folders.tree()).byId(work), isNull);
  });

  test('deletes nothing after an error', () async {
    fakes.items.failNext['deleteSelection'] = const VosskenException(
      VosskenError.internal,
      'Test',
    );
    await viewModel.delete.execute(['b']);
    expect(viewModel.delete.result, isA<Error<SelectionCounts>>());
    expect(await itemIds(), hasLength(3));
  });
}
