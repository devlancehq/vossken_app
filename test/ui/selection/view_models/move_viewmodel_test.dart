import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/ui/selection/view_models/move_viewmodel.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';
import '../../../../testing/item_samples.dart';

void main() {
  late AppFakes fakes;
  late String work;
  late String servers;
  late String staging;
  late String family;

  T ok<T>(Result<T>? result) => switch (result) {
    Ok(:final value) => value,
    Error(:final error) => throw error,
    null => throw StateError('No result'),
  };

  setUp(() async {
    fakes = AppFakes()..unlock();
    work = ok(await fakes.folders.add('Work', null));
    servers = ok(await fakes.folders.add('Servers', work));
    staging = ok(await fakes.folders.add('Staging', servers));
    family = ok(await fakes.folders.add('Family', null));
    fakes.items.seed([
      ItemSamples.item(const [], id: 'root', name: 'Root', folderId: servers),
      ItemSamples.item(const [], id: 'deep', name: 'Deep', folderId: staging),
      ItemSamples.item(const [], id: 'wifi', name: 'Wi-Fi'),
    ]);
  });

  Future<MoveViewModel> create(List<String> ids) async {
    final viewModel = MoveViewModel(
      ids: ids,
      itemRepository: fakes.items,
      folderRepository: fakes.folders,
      autoLockRepository: fakes.autoLock,
    );
    addTearDown(viewModel.dispose);
    await pumpEventQueue();
    return viewModel;
  }

  test('starts where the selection is', () async {
    final viewModel = await create([staging, 'root']);
    expect(viewModel.folder?.id, servers);
    expect(viewModel.parents.map((f) => f.name), ['Work']);
    expect(viewModel.problem, isA<MoveAlreadyThere>());
    expect(viewModel.canMove, isFalse);
    expect(viewModel.isSelected(staging), isTrue);
    expect(viewModel.items.map((i) => i.id), ['root']);
  });

  test('starts at the top when it is in several places', () async {
    final viewModel = await create(['root', 'wifi']);
    expect(viewModel.folder, isNull);
    expect(viewModel.canMove, isTrue);
  });

  test('what is inside a selected folder moves along with it', () async {
    final viewModel = await create([staging, 'deep']);
    expect(viewModel.folder?.id, servers);
    viewModel.open(family);
    await viewModel.move.execute();
    final outcome = ok(viewModel.move.result);
    expect(outcome.folder?.id, family);
    expect(outcome.counts.folders, 1);
    expect(outcome.counts.items, 0);
    expect(ok(await fakes.items.get('deep')).folderId, staging);
    expect(ok(await fakes.folders.tree()).byId(staging)?.parentId, family);
  });

  test('knows the name of a single entry', () async {
    expect((await create([servers])).name, 'Servers');
    expect((await create(['wifi'])).name, 'Wi-Fi');
    expect((await create([servers, 'wifi'])).name, isNull);
  });

  test('goes up and down', () async {
    final viewModel = await create(['wifi']);
    expect(viewModel.isCurrent(null), isTrue);
    viewModel.open(servers);
    expect(viewModel.canMove, isTrue);
    viewModel.openParent();
    expect(viewModel.folder?.id, work);
    viewModel.openParent();
    expect(viewModel.folder, isNull);
  });

  test('refuses a folder name that is taken', () async {
    ok(await fakes.folders.add('staging', family));
    final viewModel = await create([staging]);
    viewModel.open(family);
    expect(
      viewModel.problem,
      isA<MoveNameTaken>().having((p) => p.name, 'name', 'Staging'),
    );
    viewModel.open(work);
    expect(viewModel.problem, isNull);
  });

  test('refuses two folders with the same name', () async {
    final other = ok(await fakes.folders.add('Staging', family));
    final viewModel = await create([staging, other]);
    expect(viewModel.folder, isNull);
    expect(viewModel.problem, isA<MoveNameTaken>());
  });

  test('finds folders, but none that is moved', () async {
    final viewModel = await create([servers]);
    viewModel.setQuery('s');
    expect(viewModel.results, isEmpty);
    viewModel.setQuery(' FAM ');
    expect(viewModel.results.map((f) => f.id), [family]);
    viewModel.open(family);
    expect(viewModel.query, isEmpty);
    expect(viewModel.folder?.id, family);
  });

  test('goes to the top when the open folder is deleted', () async {
    final viewModel = await create(['wifi']);
    viewModel.open(family);
    await fakes.folders.delete(family);
    await pumpEventQueue();
    expect(viewModel.folder, isNull);
  });

  test('reports a failed move', () async {
    final viewModel = await create(['wifi']);
    viewModel.open(work);
    fakes.items.failNext['moveSelection'] = const VosskenException(
      VosskenError.notFound,
      'Test',
    );
    await viewModel.move.execute();
    expect(viewModel.move.result, isA<Error<MoveOutcome>>());
    expect(viewModel.canMove, isTrue);
  });
}
