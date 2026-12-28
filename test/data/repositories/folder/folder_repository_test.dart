import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/folder/folder_mapper.dart';
import 'package:vossken_app/data/repositories/folder/folder_repository_local.dart';
import 'package:vossken_app/data/services/vault_session.dart';
import 'package:vossken_app/domain/models/folder/record_counts.dart';
import 'package:vossken_app/utils/result.dart';
import 'package:vossken_core/vossken_core.dart';

import '../../../../testing/fakes/vossken_core_fake.dart';

T _value<T>(Result<T> result) => (result as Ok<T>).value;

void main() {
  late VosskenCoreFake core;
  late VaultSession session;
  late FolderRepositoryLocal folders;

  setUp(() async {
    core = VosskenCoreFake();
    session = VaultSession(core: core);
    folders = FolderRepositoryLocal(session: session);
    final vault = await core.create('test', utf8.encode('a password'));
    await session.attach(vault.handle, unlocked: true);
  });

  test('add, rename, move, stats, delete', () async {
    final work = _value(await folders.add('Work', null));
    final clients = _value(await folders.add('Clients', null));
    var tree = _value(await folders.tree());
    expect(tree.folders.map((f) => f.name), ['Clients', 'Work']);

    final rev = tree.byId(clients)!.rev;
    expect(await folders.rename(clients, rev, 'Customers'), isA<Ok<void>>());
    expect(
      await folders.move(clients, rev, work),
      isA<Error<void>>(),
      reason: 'the revision is outdated',
    );
    tree = _value(await folders.tree());
    await folders.move(clients, tree.byId(clients)!.rev, work);
    tree = _value(await folders.tree());
    expect(tree.pathOf(clients), ['Work', 'Customers']);

    const both = RecordCounts(folders: 2, items: 0);
    expect(_value(await folders.stats(work)), both);
    expect(_value(await folders.delete(work)), both);
    expect(_value(await folders.tree()).folders, isEmpty);
  });

  test('changes fire after a write, not after a read or an error', () async {
    var changes = 0;
    final subscription = folders.changes.listen((_) => changes++);
    addTearDown(subscription.cancel);
    await folders.add('Work', null);
    expect(await folders.add('work', null), isA<Error<String>>());
    await folders.tree();
    await pumpEventQueue();
    expect(changes, 1);
  });

  test('a malformed tree is refused', () {
    for (final json in <Json>[
      {},
      {'folders': 'x'},
      {
        'folders': [
          {'id': 'a'},
        ],
      },
    ]) {
      expect(
        () => folderTreeFromJson(json),
        throwsA(isA<VosskenException>()),
      );
    }
  });
}
