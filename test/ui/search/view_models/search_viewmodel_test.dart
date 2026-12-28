import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/item/search_result.dart';
import 'package:vossken_app/ui/search/view_models/search_viewmodel.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';
import '../../../../testing/item_samples.dart';

void main() {
  late AppFakes fakes;
  late String work;
  late String servers;

  Future<String> addFolder(String name, [String? parentId]) async =>
      switch (await fakes.folders.add(name, parentId)) {
        Ok(:final value) => value,
        Error(:final error) => throw error,
      };

  setUp(() async {
    fakes = AppFakes()..unlock();
    work = await addFolder('Work');
    servers = await addFolder('Mail servers', work);
    fakes.items.folderPaths[servers] = ['Work', 'Mail servers'];
    fakes.items.seed([
      ItemSamples.item(const [], id: 'a', name: 'Apple ID'),
      ItemSamples.item(const [], id: 'm', name: 'Mail'),
      ItemSamples.item(
        const [],
        id: 's',
        name: 'Mail admin',
        folderId: servers,
      ),
    ]);
  });

  Future<SearchViewModel> open({String? folderId}) async {
    final viewModel = fakes.search(folderId: folderId);
    addTearDown(viewModel.dispose);
    await pumpEventQueue();
    return viewModel;
  }

  Future<void> type(SearchViewModel viewModel, String query) async {
    viewModel.setQuery(query);
    await pumpEventQueue();
  }

  List<String> items(SearchViewModel viewModel) => [
    for (final found in viewModel.items) found.entry.item.id,
  ];
  List<String> folders(SearchViewModel viewModel) => [
    for (final folder in viewModel.folders) folder.id,
  ];

  test('finds folders and items with their place', () async {
    final viewModel = await open();
    expect(viewModel.isBlank, isTrue);
    expect(viewModel.hasResults, isFalse);

    await type(viewModel, ' mail ');
    expect(viewModel.searchedQuery, 'mail');
    expect(items(viewModel), ['m', 's']);
    expect(viewModel.items.last.entry.folderPath, ['Work', 'Mail servers']);
    expect(folders(viewModel), [servers]);
    expect(viewModel.parentPathOf(viewModel.folders.single), ['Work']);
    expect(viewModel.subfolderCount(work), 1);
  });

  test('says which field matched', () async {
    const match = FieldMatch(label: 'Notes', text: 'Call Alex', hidden: false);
    fakes.items.fieldMatches['a'] = match;
    final viewModel = await open();
    await type(viewModel, 'alex');
    expect(viewModel.items.single.match, match);
    await type(viewModel, 'apple');
    expect(viewModel.items.single.match, isNull);
  });

  test('a folder needs every word in its name', () async {
    final viewModel = await open();
    await type(viewModel, 'SERV  mail');
    expect(folders(viewModel), [servers]);
    await type(viewModel, 'mail work');
    expect(folders(viewModel), isEmpty);
  });

  test('a blank query clears the results', () async {
    final viewModel = await open();
    await type(viewModel, 'mail');
    await type(viewModel, '  ');
    expect(viewModel.hasResults, isFalse);
    expect(viewModel.searchedQuery, isEmpty);
  });

  test('ends with the results for what was typed last', () async {
    final viewModel = await open();
    viewModel
      ..setQuery('m')
      ..setQuery('ma')
      ..setQuery('apple');
    await pumpEventQueue();
    expect(viewModel.searchedQuery, 'apple');
    expect(items(viewModel), ['a']);
  });

  test('can be limited to a folder and what is in it', () async {
    final viewModel = await open(folderId: work);
    expect(viewModel.folder?.name, 'Work');
    expect(viewModel.inFolder, isTrue);
    await type(viewModel, 'mail');
    expect(items(viewModel), ['s']);
    expect(folders(viewModel), [servers]);
    await type(viewModel, 'work');
    expect(folders(viewModel), isEmpty);

    viewModel.setInFolder(false);
    await pumpEventQueue();
    expect(folders(viewModel), [work]);
  });

  test('searches the whole vault once its folder is gone', () async {
    final viewModel = await open(folderId: servers);
    await type(viewModel, 'mail');
    expect(items(viewModel), ['s']);
    await fakes.folders.delete(servers);
    await pumpEventQueue();
    expect(viewModel.folder, isNull);
    expect(items(viewModel), ['m', 's']);
  });

  test('follows changes in the vault', () async {
    final viewModel = await open();
    await type(viewModel, 'mail');
    fakes.items.seed([
      ItemSamples.item(const [], id: 'n', name: 'Mail new'),
    ]);
    await pumpEventQueue();
    expect(items(viewModel), ['m', 's', 'n']);
  });

  test('reports a failed search and tries again', () async {
    final viewModel = await open();
    const error = VosskenException(VosskenError.internal, 'Test');
    fakes.items.failNext['searchItems'] = error;
    await type(viewModel, 'mail');
    expect(viewModel.search.result, isA<Error<void>>());
    await viewModel.search.execute();
    expect(items(viewModel), ['m', 's']);

    fakes.items.failNext['listAllItems'] = error;
    fakes.items.seed([ItemSamples.item(const [], id: 'x', name: 'X')]);
    await pumpEventQueue();
    expect(viewModel.search.result, isA<Error<void>>());
    await type(viewModel, 'x');
    expect(items(viewModel), ['x']);
  });

  test('stays quiet after it was closed', () async {
    fakes.search()
      ..setQuery('mail')
      ..dispose();
    fakes.items.seed([ItemSamples.item(const [], id: 'x', name: 'X')]);
    await pumpEventQueue();
  });
}
