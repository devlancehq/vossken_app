import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/models/generator/password_options.dart';
import 'package:vossken_app/domain/models/item/vault_item.dart';
import 'package:vossken_app/utils/result.dart';

import '../../testing/fakes/repositories/folder_repository_fake.dart';
import '../../testing/fakes/repositories/generator_repository_fake.dart';
import '../../testing/fakes/repositories/item_repository_fake.dart';

void main() {
  T ok<T>(Result<T> result) => (result as Ok<T>).value;

  test('folders keep their tree, unique names and revisions', () async {
    final folders = FolderRepositoryFake();
    final work = ok(await folders.add('Work', null));
    final servers = ok(await folders.add('Servers', work));
    expect(await folders.add('work', null), isA<Error<String>>());

    final tree = ok(await folders.tree());
    expect(tree.pathOf(servers), ['Work', 'Servers']);
    expect(await folders.rename(servers, '1', 'Hosts'), isA<Ok<void>>());
    expect(await folders.rename(servers, '1', 'Old'), isA<Error<void>>());
  });

  test('items can be found, moved and deleted', () async {
    final items = ItemRepositoryFake();
    var changes = 0;
    final subscription = items.changes.listen((_) => changes++);
    addTearDown(subscription.cancel);
    items.seed([
      const VaultItem(
        id: 'a',
        rev: '1',
        name: 'Mail',
        folderId: null,
        createdAt: null,
        unsupported: false,
        fields: [],
      ),
    ]);
    expect(ok(await items.search('mai')), hasLength(1));
    await items.move('a', '1', 'f1');
    expect(ok(await items.list('f1')).single.rev, '1+');
    expect(await items.delete('a', '1'), isA<Error<void>>());
    expect(await items.delete('a', '1+'), isA<Ok<void>>());
    expect(changes, 3);
  });

  test('the generator gives a new value every time', () async {
    final generator = GeneratorRepositoryFake();
    final first = ok(await generator.generate(const PasswordOptions()));
    expect(first, hasLength(20));
    expect(
      ok(await generator.generate(const PasswordOptions())),
      isNot(first),
    );
  });
}
