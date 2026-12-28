import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/item/item_repository_local.dart';
import 'package:vossken_app/data/services/vault_session.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/folder/record_counts.dart';
import 'package:vossken_app/domain/models/item/field_draft.dart';
import 'package:vossken_app/domain/models/item/field_kind.dart';
import 'package:vossken_app/domain/models/item/field_part_name.dart';
import 'package:vossken_app/domain/models/item/field_value.dart';
import 'package:vossken_app/domain/models/item/item_draft.dart';
import 'package:vossken_app/domain/models/item/item_sort.dart';
import 'package:vossken_app/utils/result.dart';
import 'package:vossken_core/vossken_core.dart' show VaultHandle;

import '../../../../testing/fakes/vossken_core_fake.dart';

T _value<T>(Result<T> result) => (result as Ok<T>).value;

Matcher _fails(VosskenError error) => isA<Error<Object?>>().having(
  (r) => r.error,
  'error',
  isA<VosskenException>().having((e) => e.error, 'code', error),
);

void main() {
  late VosskenCoreFake core;
  late VaultSession session;
  late VaultHandle vault;
  late ItemRepositoryLocal items;
  late int changes;

  setUp(() async {
    core = VosskenCoreFake();
    session = VaultSession(core: core);
    items = ItemRepositoryLocal(session: session);
    vault = (await core.create('test', utf8.encode('a password'))).handle;
    await session.attach(vault, unlocked: true);
    core.calls.clear();
    changes = 0;
    final subscription = items.changes.listen((_) => changes++);
    addTearDown(subscription.cancel);
  });

  ItemDraft draft(String name, {String? folderId, String? password}) =>
      ItemDraft(
        name: name,
        folderId: folderId,
        fields: [
          if (password != null)
            FieldDraft(
              kind: FieldKind.password,
              label: 'Password',
              value: FieldValue.text(password),
            ),
        ],
      );

  Future<String> addFolder(String name, [String? parentId]) async =>
      (await core.addFolder(vault, name, parentId: parentId))['id']! as String;

  test('add, read, edit with a kept value, delete', () async {
    final id = _value(await items.add(draft('Mail', password: 's3cret')));
    final item = _value(await items.get(id));
    final field = item.fields.single;
    expect(field.parts[FieldPartName.value]!.hidden, isTrue);
    expect(field.parts[FieldPartName.value]!.value, isNull);

    final edit = ItemDraft(
      name: 'Mail 2',
      folderId: null,
      fields: [
        FieldDraft(
          id: field.id,
          kind: FieldKind.password,
          label: 'Password',
          value: const FieldValue.keep(),
        ),
      ],
    );
    expect(await items.update(id, item.rev, edit), isA<Ok<void>>());
    expect(
      _value(await items.reveal(id, field.id, FieldPartName.value)),
      's3cret',
    );
    expect(
      _value(await items.copy(id, field.id, FieldPartName.value)),
      's3cret',
    );

    expect(
      await items.update(id, item.rev, draft('Stale')),
      _fails(VosskenError.conflict),
    );
    expect(await items.delete(id, item.rev), _fails(VosskenError.conflict));
    final fresh = _value(await items.get(id));
    expect(fresh.name, 'Mail 2');
    expect(await items.delete(id, fresh.rev), isA<Ok<void>>());
    expect(await items.get(id), _fails(VosskenError.notFound));
    await pumpEventQueue();
    expect(changes, 3, reason: 'one for each write that worked');
  });

  test('an invalid draft never reaches the core', () async {
    const invalid = ItemDraft(
      name: 'x',
      folderId: null,
      fields: [
        FieldDraft(
          kind: FieldKind.password,
          label: '',
          value: FieldValue.keep(),
        ),
      ],
    );
    for (final result in [
      await items.add(invalid),
      await items.update('i', 'r', invalid),
    ]) {
      expect(
        ((result as Error).error as AppException).error,
        AppError.invalidDraft,
      );
    }
    expect(core.calls, isEmpty);
  });

  test('a passkey stays until it is removed, and is not copied', () async {
    final id = _value(await items.add(draft('Site', password: 'x')));
    final passkey = core.addPasskey(vault, id);
    final copy = _value(await items.duplicate(id, 'Site (copy)'));
    expect(copy.skippedPasskeys, 1);
    expect(copy.isComplete, isFalse);
    expect(_value(await items.get(copy.id)).name, 'Site (copy)');

    var item = _value(await items.get(id));
    await items.update(id, item.rev, draft('Site'));
    item = _value(await items.get(id));
    expect(item.fields.single.kind, FieldKind.passkey);
    await items.update(
      id,
      item.rev,
      draft('Site').copyWith(removeReadOnly: [passkey]),
    );
    expect(_value(await items.get(id)).fields, isEmpty);
  });

  test('every item, in each order', () async {
    final work = await addFolder('Work');
    final clients = await addFolder('Clients', work);
    final beta = _value(await items.add(draft('beta')));
    await items.add(draft('Alpha', folderId: clients));
    await items.add(draft('gamma', folderId: work));
    await items.update(
      beta,
      _value(await items.get(beta)).rev,
      draft('beta'),
    );

    Future<List<String>> names(ItemSort sort) async => [
      for (final e in _value(await items.listAll(sort))) e.item.name,
    ];
    expect(await names(ItemSort.name), ['Alpha', 'beta', 'gamma']);
    expect(await names(ItemSort.folder), ['beta', 'gamma', 'Alpha']);
    expect(await names(ItemSort.recentlyAdded), ['gamma', 'Alpha', 'beta']);
    expect(await names(ItemSort.recentlyChanged), ['beta', 'gamma', 'Alpha']);
    final first = _value(await items.listAll(ItemSort.name)).first;
    expect(first.folderPath, ['Work', 'Clients']);
    expect(first.folderId, clients);
  });

  test('a blank search never reaches the core', () async {
    await items.add(draft('Mail'));
    core.calls.clear();
    expect(_value(await items.search('  ')), isEmpty);
    expect(core.calls, isEmpty);
    expect(_value(await items.search('mai')).single.item.name, 'Mail');
  });

  test('move one item', () async {
    final work = await addFolder('Work');
    final id = _value(await items.add(draft('Mail')));
    final rev = _value(await items.get(id)).rev;
    expect(await items.move(id, rev, work), isA<Ok<void>>());
    expect(_value(await items.list(work)).single.id, id);
    expect(_value(await items.list(null)), isEmpty);
  });

  test('move and delete a selection', () async {
    final work = await addFolder('Work');
    final staging = await addFolder('Staging');
    final inside = _value(await items.add(draft('In', folderId: staging)));
    final top = _value(await items.add(draft('Top')));
    expect(
      _value(await items.moveSelection([staging, inside, top], work)),
      const RecordCounts(folders: 1, items: 1),
    );
    expect(
      await items.moveSelection([work], staging),
      _fails(VosskenError.invalidArgument),
    );
    final preview = _value(await items.previewDelete([work]));
    expect(preview.folderNames, ['Work']);
    expect(
      (preview.subfolders, preview.items, preview.itemsInside),
      (1, 2, 2),
    );
    expect(_value(await items.list(work)), hasLength(1));
    expect(_value(await items.deleteSelection([work])), preview);
    expect(await items.get(top), _fails(VosskenError.notFound));
  });

  test('2FA codes; a preview needs no vault and zeroes its value', () async {
    await session.close();
    final value = utf8.encode('JBSWY3DPEHPK3PXP');
    expect(_value(await items.totpPreview(value)).code, '654321');
    expect(value.every((b) => b == 0), isTrue);
    expect(
      await items.totpPreview(utf8.encode('!')),
      _fails(VosskenError.invalidArgument),
    );
  });

  test('a value revealed during a lock is dropped', () async {
    final id = _value(await items.add(draft('Mail', password: 's3cret')));
    final field = _value(await items.get(id)).fields.single.id;
    // The core's answer is already on its way when the lock comes.
    final reveal = items.reveal(id, field, FieldPartName.value);
    unawaited(session.lock());
    expect(await reveal, _fails(VosskenError.locked));
  });
}
