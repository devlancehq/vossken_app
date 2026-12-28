import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/item/vault_item.dart';
import 'package:vossken_app/ui/vault/view_models/vault_viewmodel.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';

void main() {
  late AppFakes fakes;

  setUp(() => fakes = AppFakes()..unlock());

  VaultItem item(String id, {String? folderId}) => VaultItem(
    id: id,
    rev: '1',
    name: id,
    folderId: folderId,
    createdAt: null,
    unsupported: false,
    fields: const [],
  );

  Future<String> addFolder(String name, [String? parentId]) async =>
      switch (await fakes.folders.add(name, parentId)) {
        Ok(:final value) => value,
        Error(:final error) => throw error,
      };

  Future<VaultViewModel> open() async {
    final viewModel = fakes.vault();
    addTearDown(viewModel.dispose);
    await pumpEventQueue();
    return viewModel;
  }

  List<String> names(VaultViewModel viewModel) => [
    for (final folder in viewModel.visibleFolders) folder.name,
  ];

  test('knows an empty vault only after loading', () async {
    final viewModel = fakes.vault();
    addTearDown(viewModel.dispose);
    expect(viewModel.isEmpty, isFalse);
    await pumpEventQueue();
    expect(viewModel.isEmpty, isTrue);
  });

  test('lists the top level and counts the whole vault', () async {
    final work = await addFolder('Work');
    final servers = await addFolder('Servers', work);
    fakes.folders.itemCounts.addAll({work: 1, servers: 2});
    fakes.items.seed([item('Wi-Fi'), item('Mail', folderId: work)]);

    final viewModel = await open();
    expect(viewModel.isEmpty, isFalse);
    expect(viewModel.folders.single.name, 'Work');
    expect(viewModel.subfolderCount(work), 1);
    expect(viewModel.items.single.name, 'Wi-Fi');
    expect(viewModel.totalItems, 4);
  });

  test('is not empty with nothing but a folder', () async {
    await addFolder('Work');
    expect((await open()).isEmpty, isFalse);
  });

  test('loads again after every change, also while loading', () async {
    final viewModel = await open();
    fakes.items.seed([item('a')]);
    fakes.items.seed([item('b')]);
    await pumpEventQueue();
    expect(viewModel.items, hasLength(2));
    await addFolder('Work');
    await pumpEventQueue();
    expect(viewModel.folders, hasLength(1));
  });

  test('opens a folder and shows where it is in the tree', () async {
    final work = await addFolder('Work');
    final servers = await addFolder('Servers', work);
    fakes.items.seed([item('Wi-Fi'), item('Root key', folderId: servers)]);
    final viewModel = await open();
    expect(names(viewModel), ['Work']);

    viewModel.openFolder(servers);
    await pumpEventQueue();
    expect(viewModel.folder?.name, 'Servers');
    expect(viewModel.parentPath, ['Work']);
    expect(viewModel.items.single.name, 'Root key');
    expect(names(viewModel), ['Work', 'Servers']);

    viewModel.toggleExpanded(null);
    expect(names(viewModel), isEmpty);
    expect(viewModel.isExpanded(work), isTrue);

    viewModel.openFolder(null);
    await pumpEventQueue();
    expect(viewModel.folder, isNull);
    expect(viewModel.items.single.name, 'Wi-Fi');
  });

  test('lists all items until a folder is opened', () async {
    final work = await addFolder('Work');
    final viewModel = await open();
    viewModel
      ..openFolder(work)
      ..openItem('a');
    await pumpEventQueue();

    viewModel.openAllItems();
    await pumpEventQueue();
    expect(viewModel.showsAllItems, isTrue);
    expect(viewModel.folder, isNull);
    expect(viewModel.openItemId, isNull);

    viewModel.openFolder(work);
    await pumpEventQueue();
    expect(viewModel.showsAllItems, isFalse);
    expect(viewModel.folder?.name, 'Work');
  });

  test('opens a found item with its folder, unless one is edited', () async {
    final work = await addFolder('Work');
    final viewModel = await open();
    viewModel.openItemIn(work, 'a');
    await pumpEventQueue();
    expect(viewModel.folder?.name, 'Work');
    expect(viewModel.openItemId, 'a');

    viewModel.startNewItem();
    viewModel.openItemIn(null, 'b');
    expect(viewModel.wantsToLeaveEditor, isTrue);
    expect(viewModel.openItemId, 'a');
    viewModel
      ..keepEditor()
      ..closeEditor();
    expect(viewModel.openItemId, 'a');

    viewModel
      ..startNewItem()
      ..openItemIn(null, 'b')
      ..closeEditor();
    await pumpEventQueue();
    expect(viewModel.wantsToLeaveEditor, isFalse);
    expect(viewModel.folder, isNull);
    expect(viewModel.openItemId, 'b');
  });

  test('selects in the list that is shown', () async {
    final work = await addFolder('Work');
    final viewModel = await open();
    viewModel.selection.selectAll();
    expect(viewModel.selection.ids, {work});

    viewModel.openAllItems();
    await pumpEventQueue();
    expect(viewModel.selection, same(viewModel.allItemsSelection));
    expect(viewModel.selection.isActive, isFalse);
    viewModel.selection.include('a');

    viewModel.openFolder(null);
    await pumpEventQueue();
    expect(viewModel.allItemsSelection.isActive, isFalse);
    expect(viewModel.selection.isActive, isFalse);
  });

  test('opens the closest folder that is left', () async {
    final work = await addFolder('Work');
    final servers = await addFolder('Servers', work);
    final viewModel = await open();
    viewModel.openFolder(servers);
    await pumpEventQueue();
    await fakes.folders.delete(servers);
    await pumpEventQueue();
    expect(viewModel.folder?.name, 'Work');
  });

  test('goes to the top level when the open folder is gone', () async {
    fakes.items.seed([item('Wi-Fi')]);
    final viewModel = await open();
    viewModel.openFolder('deleted');
    await pumpEventQueue();
    expect(viewModel.folder, isNull);
    expect(viewModel.items, hasLength(1));
  });

  test('reports a failed load and tries again', () async {
    fakes.items.failNext['listItems'] = const VosskenException(
      VosskenError.internal,
      'Test',
    );
    final viewModel = await open();
    expect(viewModel.load.result, isA<Error<void>>());
    expect(viewModel.loaded, isFalse);

    await viewModel.load.execute();
    expect(viewModel.load.result, isA<Ok<void>>());
    expect(viewModel.loaded, isTrue);
  });

  test('counts damaged records until the notice is dismissed', () async {
    fakes.session.damaged = ['a', 'b'];
    final viewModel = await open();
    expect(viewModel.damagedCount, 2);
    viewModel.dismissDamaged();
    expect(viewModel.damagedCount, 0);
  });

  test('shows one item until it is closed or a folder is opened', () async {
    final work = await addFolder('Work');
    fakes.items.seed([item('a'), item('b')]);
    final viewModel = await open();
    expect(viewModel.openItemSummary, isNull);

    viewModel.openItem('a');
    viewModel.openItem('b');
    expect(viewModel.openItemId, 'b');
    expect(viewModel.openItemSummary?.name, 'b');

    viewModel.closeItem();
    expect(viewModel.openItemId, isNull);

    viewModel
      ..openItem('a')
      ..openFolder(work);
    expect(viewModel.openItemId, isNull);
  });

  test('opens one item at a time for changes', () async {
    fakes.items.seed([item('a'), item('b')]);
    final viewModel = await open();
    viewModel
      ..openItem('a')
      ..startEditItem('a')
      ..startNewItem()
      ..startEditItem('b');
    expect(viewModel.editingItemId, 'a');
    expect(viewModel.addingItem, isFalse);

    viewModel.closeEditor();
    expect(viewModel.isEditing, isFalse);
    expect(viewModel.openItemId, 'a');

    viewModel
      ..startNewItem()
      ..startEditItem('a');
    expect(viewModel.addingItem, isTrue);
    expect(viewModel.editingItemId, isNull);
  });

  test('stays quiet after it was closed', () async {
    final viewModel = fakes.vault();
    viewModel.dispose();
    fakes.items.seed([item('a')]);
    await pumpEventQueue();
  });
}
