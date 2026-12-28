import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/folder/folder.dart';
import 'package:vossken_app/ui/folder/view_models/folder_delete_viewmodel.dart';
import 'package:vossken_app/ui/folder/view_models/folder_name_viewmodel.dart';
import 'package:vossken_app/ui/folder/view_models/folder_viewmodel.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';
import '../../../../testing/item_samples.dart';

void main() {
  late AppFakes fakes;
  late String work;
  late String servers;

  T ok<T>(Result<T> result) => switch (result) {
    Ok(:final value) => value,
    Error(:final error) => throw error,
  };

  Future<Folder> folder(String id) async =>
      ok(await fakes.folders.tree()).byId(id)!;

  setUp(() async {
    fakes = AppFakes()..unlock();
    work = ok(await fakes.folders.add('Work', null));
    servers = ok(await fakes.folders.add('Servers', work));
    ok(await fakes.folders.add('Staging', servers));
    fakes.folders.itemCounts.addAll({work: 1, servers: 2});
    fakes.items.seed([
      ItemSamples.item(const [], id: 'a', name: 'Root', folderId: servers),
      ItemSamples.item(const [], id: 'b', name: 'Wi-Fi'),
    ]);
  });

  group('folder', () {
    Future<FolderViewModel> open(String id) async {
      final viewModel = FolderViewModel(
        folderId: id,
        itemRepository: fakes.items,
        folderRepository: fakes.folders,
      );
      addTearDown(viewModel.dispose);
      await pumpEventQueue();
      return viewModel;
    }

    test('shows what is directly inside and follows changes', () async {
      final viewModel = await open(servers);
      expect(viewModel.folder?.name, 'Servers');
      expect(viewModel.parentPath, ['Work']);
      expect(viewModel.folders.single.name, 'Staging');
      expect(viewModel.items.single.name, 'Root');

      await fakes.folders.add('Backups', servers);
      await pumpEventQueue();
      expect(viewModel.folders, hasLength(2));
    });

    test('keeps its content when the folder is deleted', () async {
      final viewModel = await open(servers);
      await fakes.folders.delete(work);
      await pumpEventQueue();
      expect(viewModel.isGone, isTrue);
      expect(viewModel.folder?.name, 'Servers');
    });

    test('reports a failed load and tries again', () async {
      fakes.items.failNext['listItems'] = const VosskenException(
        VosskenError.internal,
        'Test',
      );
      final viewModel = await open(servers);
      expect(viewModel.load.result, isA<Error<void>>());
      expect(viewModel.isGone, isFalse);
      await viewModel.load.execute();
      expect(viewModel.items, hasLength(1));
    });
  });

  group('name', () {
    FolderNameViewModel form({Folder? folder, String? parentId}) {
      final viewModel = FolderNameViewModel(
        folderRepository: fakes.folders,
        autoLockRepository: fakes.autoLock,
        folder: folder,
        parentId: parentId,
      );
      addTearDown(viewModel.dispose);
      return viewModel;
    }

    test('creates a folder without the spaces around its name', () async {
      final viewModel = form(parentId: work);
      expect(viewModel.canSave, isFalse);
      viewModel.setName('  ');
      expect(viewModel.canSave, isFalse);
      viewModel.setName(' Clients ');
      await viewModel.save.execute();
      final tree = ok(await fakes.folders.tree());
      expect(
        [for (final folder in tree.childrenOf(work)) folder.name],
        ['Clients', 'Servers'],
      );
    });

    test('names the folder that already has the name', () async {
      final viewModel = form(parentId: work)..setName('servers');
      await viewModel.save.execute();
      expect(
        viewModel.problem,
        isA<FolderNameTaken>().having((p) => p.name, 'name', 'Servers'),
      );
      viewModel.setName('servers 2');
      expect(viewModel.problem, isNull);
    });

    test('tells a name that is too long from one that is taken', () async {
      final viewModel = form()..setName('ü' * 128);
      await viewModel.save.execute();
      expect(viewModel.problem, isA<FolderNameTooLong>());
    });

    test('renames a folder that changed since it was shown', () async {
      final shown = await folder(servers);
      ok(await fakes.folders.rename(servers, shown.rev, 'Hosts'));
      final viewModel = form(folder: shown)..setName('Machines');
      await viewModel.save.execute();
      expect(viewModel.save.result, isA<Ok<void>>());
      expect((await folder(servers)).name, 'Machines');
    });

    test('can change only the case, and saves nothing when equal', () async {
      final viewModel = form(folder: await folder(servers));
      fakes.log.clear();
      await viewModel.save.execute();
      expect(viewModel.save.result, isA<Ok<void>>());
      expect(fakes.log, isEmpty);

      viewModel.setName('SERVERS');
      await viewModel.save.execute();
      expect((await folder(servers)).name, 'SERVERS');
    });

    test('reports a folder that is gone', () async {
      final viewModel = form(folder: await folder(servers))..setName('New');
      await fakes.folders.delete(servers);
      await viewModel.save.execute();
      expect(viewModel.problem, isA<FolderNotSaved>());
    });
  });

  test('counts what a delete removes, then deletes it', () async {
    final viewModel = FolderDeleteViewModel(folderRepository: fakes.folders);
    addTearDown(viewModel.dispose);
    await viewModel.check.execute(work);
    final deletion = ok(viewModel.check.result!);
    expect(deletion.folderNames, ['Work', 'Servers', 'Staging']);
    expect(deletion.items, 3);
    expect(deletion.isEmptyFolder, isFalse);

    await viewModel.delete.execute(work);
    expect(ok(await fakes.folders.tree()).folders, isEmpty);
    await viewModel.check.execute(work);
    expect(viewModel.check.result, isA<Error<Object?>>());
  });
}
