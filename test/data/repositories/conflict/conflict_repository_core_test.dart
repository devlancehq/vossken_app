// Runs against the real libvossken, in a throwaway folder.
@TestOn('mac-os')
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/conflict/conflict_repository_local.dart';
import 'package:vossken_app/data/repositories/item/item_repository_local.dart';
import 'package:vossken_app/data/repositories/session/session_repository_local.dart';
import 'package:vossken_app/data/services/file_service.dart';
import 'package:vossken_app/data/services/vault_path_service.dart';
import 'package:vossken_app/data/services/vault_session.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/conflict/conflict_choice.dart';
import 'package:vossken_app/domain/models/item/field_draft.dart';
import 'package:vossken_app/domain/models/item/field_kind.dart';
import 'package:vossken_app/domain/models/item/field_part_name.dart';
import 'package:vossken_app/domain/models/item/field_value.dart';
import 'package:vossken_app/domain/models/item/item_draft.dart';
import 'package:vossken_app/utils/result.dart';
import 'package:vossken_core/vossken_core.dart'
    show FfiVosskenCore, ImportMode, VosskenCore;

const _password = 'correct horse battery staple';

Uint8List _bytes(String s) => utf8.encode(s);

T _value<T>(Result<T> result) => switch (result) {
  Ok(:final value) => value,
  Error(:final error) => fail(
    error is VosskenException ? '$error ${error.message}' : '$error',
  ),
};

class _Paths implements VaultPathService {
  _Paths(this.path);

  final String path;

  @override
  Future<Result<String>> vaultFilePath() async => Result.ok(path);

  @override
  Object? noSuchMethod(Invocation invocation) =>
      super.noSuchMethod(invocation);
}

class _Device {
  _Device(VosskenCore core, this.path) : session = VaultSession(core: core) {
    vault = SessionRepositoryLocal(
      session: session,
      vaultPathService: _Paths(path),
      fileService: const FileService(),
    );
    items = ItemRepositoryLocal(session: session);
    conflicts = ConflictRepositoryLocal(session: session);
  }

  final String path;
  final VaultSession session;
  late final SessionRepositoryLocal vault;
  late final ItemRepositoryLocal items;
  late final ConflictRepositoryLocal conflicts;
}

void main() {
  late VosskenCore core;
  late Directory directory;

  setUpAll(() async => core = await FfiVosskenCore.load());
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('vossken_conflicts_');
  });
  tearDown(() => directory.delete(recursive: true));

  ItemDraft draft(String user, String password) => ItemDraft(
    name: 'GitHub',
    folderId: null,
    fields: [
      FieldDraft(
        kind: FieldKind.username,
        label: 'Username',
        value: FieldValue.text(user),
      ),
      FieldDraft(
        kind: FieldKind.password,
        label: 'Password',
        value: FieldValue.text(password),
      ),
    ],
  );

  test('compares both versions and keeps what was chosen', () async {
    final one = _Device(core, '${directory.path}/one.vault');
    addTearDown(one.session.close);
    _value(await one.vault.load());
    final secretKey = _value(await one.vault.create(_bytes(_password)));
    final id = _value(await one.items.add(draft('sam', 'first')));
    expect(_value(await one.conflicts.list()), isEmpty);

    Future<String> export(_Device device, String name) async {
      final path = '${directory.path}/$name.backup';
      _value(
        await device.session.runUnlocked(
          (core, vault) => core.export(vault, path),
        ),
      );
      return path;
    }

    Future<void> import(_Device device, String path) async => _value(
      await device.session.runUnlocked(
        (core, vault) => core.import(
          vault,
          path,
          _bytes(_password),
          _bytes(secretKey),
          ImportMode.merge,
        ),
        writes: true,
      ),
    );

    // A restored vault counts as another device.
    final two = _Device(core, '${directory.path}/two.vault');
    addTearDown(two.session.close);
    final restored = await core.restore(
      two.path,
      await export(one, 'start'),
      _bytes(_password),
      _bytes(secretKey),
    );
    await core.close(restored.handle);
    _value(await two.vault.load());
    _value(await two.vault.unlock(_bytes(_password), _bytes(secretKey)));

    Future<void> edit(_Device device, String password) async {
      final item = _value(await device.items.get(id));
      final edited = draft('sam', password);
      _value(
        await device.items.update(
          id,
          item.rev,
          edited.copyWith(
            fields: [
              for (final (index, field) in edited.fields.indexed)
                field.copyWith(id: item.fields[index].id),
            ],
          ),
        ),
      );
    }

    for (final (round, choice) in ConflictChoice.values.indexed) {
      await edit(one, 'one $round');
      await edit(two, 'two $round');
      await import(one, await export(two, 'two $round'));

      final conflict = _value(await one.conflicts.list()).single;
      expect(conflict.item.id, id);
      expect(conflict.itemOrigin, isNotNull);
      expect(conflict.copyOrigin, isNotNull);
      final comparison = _value(
        await one.conflicts.compare(conflict.copy.id),
      );
      expect(comparison.copy.conflictOf, id);
      expect(comparison.sameName && comparison.sameFolder, isTrue);
      expect(
        [
          for (final field in comparison.fields)
            (field.field.kind, field.same),
        ],
        [(FieldKind.username, true), (FieldKind.password, false)],
      );
      Future<String> password(String itemId, String fieldId) async => _value(
        await one.items.reveal(itemId, fieldId, FieldPartName.value),
      );
      final hidden = comparison.fields.last;
      final current = await password(id, hidden.inItem!.id);
      final other = await password(comparison.copy.id, hidden.inCopy!.id);
      expect({current, other}, {'one $round', 'two $round'});

      _value(await one.conflicts.resolve(comparison, choice));
      expect(
        await one.conflicts.resolve(comparison, choice),
        isA<Error<void>>(),
      );
      expect(_value(await one.conflicts.list()), isEmpty);
      final kept = _value(await one.items.get(id));
      expect(
        await password(id, kept.fields.last.id),
        choice == ConflictChoice.other ? other : current,
      );
      expect(
        _value(await one.items.list(null)),
        hasLength(choice == ConflictChoice.both ? 2 : 1),
      );
      // The other device takes the outcome over before the next round.
      await import(two, await export(one, 'one $round'));
    }
  });
}
