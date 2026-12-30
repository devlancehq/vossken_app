// Runs against the real libvossken, in a throwaway folder.
@TestOn('mac-os')
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/folder/folder_repository_local.dart';
import 'package:vossken_app/data/repositories/generator/generator_repository_local.dart';
import 'package:vossken_app/data/repositories/item/item_repository_local.dart';
import 'package:vossken_app/data/repositories/session/session_repository_local.dart';
import 'package:vossken_app/data/services/file_service.dart';
import 'package:vossken_app/data/services/vault_path_service.dart';
import 'package:vossken_app/data/services/vault_session.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/generator/password_options.dart';
import 'package:vossken_app/domain/models/item/field_draft.dart';
import 'package:vossken_app/domain/models/item/field_kind.dart';
import 'package:vossken_app/domain/models/item/field_part_name.dart';
import 'package:vossken_app/domain/models/item/field_value.dart';
import 'package:vossken_app/domain/models/item/item_draft.dart';
import 'package:vossken_app/domain/models/item/item_icon.dart';
import 'package:vossken_app/domain/models/item/item_sort.dart';
import 'package:vossken_app/domain/models/item/key_encoding.dart';
import 'package:vossken_app/domain/models/item/key_info.dart';
import 'package:vossken_app/domain/models/item/search_result.dart';
import 'package:vossken_app/domain/models/item/totp_algorithm.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/utils/result.dart';
import 'package:vossken_core/vossken_core.dart'
    show FfiVosskenCore, VosskenCore;

const _password = 'correct horse battery staple';

Uint8List _bytes(String s) => utf8.encode(s);

T _value<T>(Result<T> result) => switch (result) {
  Ok(:final value) => value,
  Error(:final error) => fail(
    error is VosskenException ? '$error ${error.message}' : '$error',
  ),
};

Matcher _fails(VosskenError error) => isA<Error<Object?>>().having(
  (r) => r.error,
  'error',
  isA<VosskenException>().having((e) => e.error, 'code', error),
);

class _Paths implements VaultPathService {
  _Paths(this.path);

  final String path;

  @override
  Future<Result<String>> vaultFilePath() async => Result.ok(path);

  @override
  Object? noSuchMethod(Invocation invocation) =>
      super.noSuchMethod(invocation);
}

void main() {
  late VosskenCore core;
  late Directory directory;
  late VaultSession session;
  late SessionRepositoryLocal vault;
  late ItemRepositoryLocal items;
  late FolderRepositoryLocal folders;

  void start() {
    session = VaultSession(core: core);
    vault = SessionRepositoryLocal(
      session: session,
      vaultPathService: _Paths('${directory.path}/test.vault'),
      fileService: const FileService(),
    );
    items = ItemRepositoryLocal(session: session);
    folders = FolderRepositoryLocal(session: session);
  }

  setUpAll(() async => core = await FfiVosskenCore.load());

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('vossken_items_');
    start();
  });

  tearDown(() async {
    await session.close();
    await directory.delete(recursive: true);
  });

  test('the life of a vault', () async {
    expect(_value(await vault.load()), VaultState.none);
    final secretKey = _value(await vault.create(_bytes(_password)));
    expect(vault.isUnlocked, isTrue);
    expect(_value(await vault.damagedIds()), isEmpty);
    expect(_value(await vault.checkOutsideChanges()), isFalse);
    final binding = _value(await vault.biometricBinding());
    expect(binding, startsWith('vault:${_value(await vault.vaultId())}|'));
    final key = _value(await vault.biometricKey(_bytes(_password)));
    await session.close();

    start();
    expect(_value(await vault.load()), VaultState.locked);
    expect(_value(await vault.biometricBinding()), binding);
    expect(
      await vault.unlock(_bytes('wrong password'), _bytes(secretKey)),
      _fails(VosskenError.wrongPassword),
    );
    _value(await vault.unlock(_bytes(_password), _bytes(secretKey)));
    _value(await vault.lock());
    expect(await folders.tree(), _fails(VosskenError.locked));
    _value(await vault.unlockWithMasterKey(key, _bytes(secretKey)));

    // A lock during a slow unlock wins.
    _value(await vault.lock());
    final unlocking = vault.unlock(_bytes(_password), _bytes(secretKey));
    _value(await vault.lock());
    expect(await unlocking, _fails(VosskenError.locked));
    expect(vault.state, VaultState.locked);

    _value(await vault.unlock(_bytes(_password), _bytes(secretKey)));
    _value(
      await vault.changePassword(_bytes(_password), _bytes('another one 123')),
    );
    expect(
      await vault.deleteVault(_bytes(_password)),
      _fails(VosskenError.wrongPassword),
    );
    _value(await vault.deleteVault(_bytes('another one 123')));
    expect(vault.state, VaultState.none);
    expect(directory.listSync(), isEmpty);
  });

  test('every kind of field, saved, edited and searched', () async {
    _value(await vault.create(_bytes(_password)));
    final work = _value(await folders.add('Work', null));
    FieldDraft field(FieldKind kind, FieldValue value) =>
        FieldDraft(kind: kind, label: kind.name, value: value);

    final id = _value(
      await items.add(
        ItemDraft(
          name: 'Everything',
          folderId: work,
          fields: [
            for (final (kind, text) in [
              (FieldKind.text, 'plain'),
              (FieldKind.username, 'sam'),
              (FieldKind.email, 'sam@example.com'),
              (FieldKind.phone, '+31 20 000 0000'),
              (FieldKind.url, 'https://example.com'),
              (FieldKind.date, '2030-01-02'),
              (FieldKind.note, 'a note'),
              (FieldKind.password, 's3cret'),
              (FieldKind.pin, '1234'),
              // Not a valid phrase. The words are never checked.
              (
                FieldKind.walletWords,
                '${'abandon ' * 11}abaut',
              ),
            ])
              field(kind, FieldValue.text(text)),
            field(
              FieldKind.totp,
              const FieldValue.totp(
                secret: 'JBSWY3DPEHPK3PXP',
                algorithm: TotpAlgorithm.sha256,
                digits: 8,
                issuer: 'Example',
              ),
            ),
            field(
              FieldKind.key,
              const FieldValue.key(value: 'token-123'),
            ),
            field(
              FieldKind.key,
              const FieldValue.key(
                value: '/wA=',
                encoding: KeyEncoding.base64,
                fileName: 'id_test',
              ),
            ),
          ],
        ),
      ),
    );

    final item = _value(await items.get(id));
    expect(item.folderId, work);
    expect(item.createdAt, isNotNull);
    expect(item.fields, hasLength(13));
    for (final field in item.fields) {
      expect(field.kind!.parts, field.parts.keys.toSet());
      expect(field.unknown || field.readOnly, isFalse);
    }
    final [..., wallet, totp, token, file] = item.fields;
    expect(totp.totp!.algorithm, TotpAlgorithm.sha256);
    expect(wallet.wordCount, 12);
    expect(token.key, const KeyInfo(encoding: KeyEncoding.text, size: 9));
    expect(file.key, const KeyInfo(encoding: KeyEncoding.base64, size: 2));
    expect(file.summary, 'id_test');
    expect(_value(await items.totpCode(id, totp.id)).code, hasLength(8));
    expect(
      _value(await items.reveal(id, wallet.id, FieldPartName.value)),
      endsWith(' abaut'),
    );
    expect(
      await items.copy(id, wallet.id, FieldPartName.value),
      isA<Error<String>>(),
    );

    // An edit that keeps every secret.
    _value(
      await items.update(
        id,
        item.rev,
        ItemDraft(
          name: 'Less',
          folderId: null,
          fields: [
            FieldDraft(
              id: file.id,
              kind: FieldKind.key,
              label: 'Key',
              value: const FieldValue.key(
                fileName: 'id_new',
                keepParts: {FieldPartName.value},
              ),
            ),
            FieldDraft(
              id: totp.id,
              kind: FieldKind.totp,
              label: '2FA',
              value: const FieldValue.keep(),
            ),
          ],
        ),
      ),
    );
    expect(
      await items.delete(id, item.rev),
      _fails(VosskenError.conflict),
    );
    final edited = _value(await items.get(id));
    expect(
      edited.fields.first.parts[FieldPartName.fileName]!.value,
      'id_new',
    );
    expect(edited.fields.first.key!.encoding, KeyEncoding.base64);
    expect(
      _value(await items.reveal(id, file.id, FieldPartName.value)),
      '/wA=',
    );
    expect(edited.icon, ItemIcon.key);

    final byName = _value(await items.search('less')).single;
    expect(byName.item.id, id);
    expect(byName.match, isNull);
    expect(
      _value(await items.search('ID_NEW')).single.match,
      const FieldMatch(label: 'Key', text: 'id_new', hidden: true),
    );
    expect(
      _value(await items.search('2fa')).single.match,
      const FieldMatch(label: '2FA', hidden: true),
    );
    expect(_value(await items.search('no such thing')), isEmpty);
    final copy = _value(await items.duplicate(id, 'Copy'));
    expect(copy.isComplete, isTrue);
    expect(
      _value(await items.listAll(ItemSort.name)).map((e) => e.item.name),
      ['Copy', 'Less'],
    );
  });

  test('a passkey can be seen and removed', () async {
    _value(await vault.create(_bytes(_password)));
    final id = _value(
      await items.add(
        const ItemDraft(
          name: 'Example',
          folderId: null,
          fields: [
            FieldDraft(
              kind: FieldKind.url,
              label: 'Website',
              value: FieldValue.text('https://example.com'),
            ),
            FieldDraft(
              kind: FieldKind.text,
              label: 'Hint',
              hidden: true,
              value: FieldValue.text('hidden text'),
            ),
            FieldDraft(
              kind: FieldKind.key,
              label: 'Key',
              value: FieldValue.key(value: 'token-123', fileName: 'id_test'),
            ),
            FieldDraft(
              kind: FieldKind.totp,
              label: '2FA',
              value: FieldValue.totp(secret: 'JBSWY3DPEHPK3PXP'),
            ),
          ],
        ),
      ),
    );
    final before = _value(await items.get(id));
    _value(
      await session.run(
        (core, vault) => core.passkeyCreate(vault, {
          'request': {
            'caller': {'kind': 'web', 'origin': 'https://example.com'},
            'options': jsonEncode({
              'rp': {'id': 'example.com'},
              'user': {'id': 'dXNlcg', 'name': 'sam', 'displayName': 'Sam'},
              'challenge': 'YQ',
            }),
            'itemId': id,
            'rev': before.rev,
          },
        }),
      ),
    );

    final item = _value(await items.get(id));
    final passkey = item.fields.firstWhere((f) => f.kind == FieldKind.passkey);
    expect(passkey.readOnly, isTrue);
    expect(passkey.website, 'example.com');
    expect(passkey.passkeyAccount, 'sam · example.com');
    expect(passkey.mayProtectData, isTrue);
    expect(
      DateTime.now().difference(passkey.passkeyCreatedAt!).inMinutes,
      0,
    );

    _value(
      await items.update(id, item.rev, ItemDraft.removing(item, [passkey.id])),
    );
    final after = _value(await items.get(id));
    expect(after.fields, before.fields);
    final [_, hint, key, _] = after.fields;
    expect(
      _value(await items.reveal(id, hint.id, FieldPartName.value)),
      'hidden text',
    );
    expect(
      _value(await items.reveal(id, key.id, FieldPartName.value)),
      'token-123',
    );
  });

  test('folders and selections', () async {
    _value(await vault.create(_bytes(_password)));
    final work = _value(await folders.add('Work', null));
    final clients = _value(await folders.add('Clients', null));
    expect(
      await folders.add('work', null),
      _fails(VosskenError.invalidArgument),
    );
    ItemDraft draft(String name, String? folderId) =>
        ItemDraft(name: name, folderId: folderId, fields: const []);
    final a = _value(await items.add(draft('A', clients)));
    final b = _value(await items.add(draft('B', null)));

    var tree = _value(await folders.tree());
    _value(await folders.rename(clients, tree.byId(clients)!.rev, 'People'));
    final moved = _value(await items.moveSelection([clients, a, b], work));
    expect((moved.folders, moved.items), (1, 1));
    tree = _value(await folders.tree());
    expect(tree.pathOf(clients), ['Work', 'People']);
    expect(tree.byId(work)!.allItems, 2);

    _value(await folders.move(clients, tree.byId(clients)!.rev, null));
    _value(await items.move(b, _value(await items.get(b)).rev, clients));
    final stats = _value(await folders.stats(clients));
    expect((stats.folders, stats.items), (1, 2));

    final one = _value(await items.previewDelete([a]));
    expect((one.folders, one.items), (0, 1));
    expect(one.folderNames, isEmpty);
    final preview = _value(await items.previewDelete([clients, work]));
    expect((preview.folders, preview.itemsInside), (2, 2));
    _value(await folders.delete(work));
    _value(await items.deleteSelection([clients]));
    expect(_value(await folders.tree()).folders, isEmpty);
    expect(_value(await items.listAll(ItemSort.folder)), isEmpty);
  });

  test('without a vault: 2FA preview and generator', () async {
    expect(
      _value(await items.totpPreview(_bytes('JBSWY3DPEHPK3PXP'))).code,
      hasLength(6),
    );
    final generator = GeneratorRepositoryLocal(session: session);
    expect(
      _value(await generator.generate(const PasswordOptions(length: 24))),
      hasLength(24),
    );
    expect(
      _value(await generator.generate(PasswordOptions.suggestion)).split('-'),
      hasLength(5),
    );
    expect(
      await generator.generate(const PasswordOptions(length: 4)),
      _fails(VosskenError.invalidArgument),
    );
  });
}
