// Runs against the real libvossken, which the build hook bundles for the
// host. Each test uses a throwaway vault in a temporary folder; the passwords
// here are test values.
@TestOn('mac-os')
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:vossken_core/vossken_core.dart';

Uint8List bytes(String s) => utf8.encode(s);

bool zeroed(Uint8List b) => b.every((x) => x == 0);

Matcher throwsVossken(VosskenError error) => throwsA(
  isA<VosskenException>().having((e) => e.error, 'error', error),
);

const _password = 'correct horse battery staple';

void main() {
  late Directory dir;
  late VosskenCore core;

  setUpAll(() async => core = await FfiVosskenCore.load());

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('vossken_core_test_');
  });

  tearDown(() => dir.delete(recursive: true));

  String path(String name) => '${dir.path}/$name';

  /// A new unlocked vault and its Secret Key.
  Future<({VaultHandle vault, String secretKey})> newVault() async {
    final created = await core.create(path('test.vault'), bytes(_password));
    return (vault: created.handle, secretKey: created.secretKey);
  }

  test('reports ABI 1', () async {
    expect((await core.version())['abi'], libvosskenAbi);
  });

  test('lists the names of the logins, without passwords', () async {
    final (:vault, secretKey: _) = await newVault();
    await core.addItem(
      vault,
      bytes(
        '{"name":"Mail","fields":['
        '{"kind":"url","label":"Website","value":"https://example.com"},'
        '{"kind":"username","label":"Username","value":"anna"},'
        '{"kind":"password","label":"Password","value":"one"}]}',
      ),
    );
    final names = await core.credIdentities(vault);
    final login = (names['logins']! as List).single as Map;
    expect(login..remove('itemId'), {
      'website': 'example.com',
      'username': 'anna',
      'hasPassword': true,
      'hasTotp': false,
    });
    expect(names['passkeys'], isEmpty);
  });

  test('create, lock, unlock; secret inputs are zeroed', () async {
    final pw = bytes(_password);
    final created = await core.create(path('test.vault'), pw);
    expect(zeroed(pw), isTrue);
    expect(created.secretKey, startsWith('V1-'));

    final v = created.handle;
    await core.lock(v);
    expect((await core.status(v))['locked'], isTrue);
    await expectLater(core.listTree(v), throwsVossken(VosskenError.locked));

    final wrong = bytes('not the password');
    final sk = bytes(created.secretKey);
    await expectLater(
      core.unlock(v, wrong, sk),
      throwsVossken(VosskenError.wrongPassword),
    );
    expect(
      zeroed(wrong) && zeroed(sk),
      isTrue,
      reason: 'zeroed on failure too',
    );

    final result = await core.unlock(
      v,
      bytes(_password),
      bytes(created.secretKey),
    );
    expect(result['damaged'], isEmpty);
    expect((await core.status(v))['locked'], isFalse);
    await core.close(v);
    await expectLater(
      core.status(v),
      throwsVossken(VosskenError.invalidHandle),
    );
  });

  test('a vault reopens from its file', () async {
    final (:vault, :secretKey) = await newVault();
    await core.close(vault);
    final again = await core.open(path('test.vault'));
    expect((await core.status(again))['locked'], isTrue);
    await core.unlock(again, bytes(_password), bytes(secretKey));
    await core.close(again);
  });

  test('items: hidden values come only from reveal and copy', () async {
    final (:vault, secretKey: _) = await newVault();
    final folder = await core.addFolder(vault, 'Work');
    final item = bytes(
      jsonEncode({
        'name': 'Mail',
        'folderId': folder['id'],
        'fields': [
          {'id': 'u', 'kind': 'username', 'label': 'User', 'value': 'sam'},
          {
            'id': 'p',
            'kind': 'password',
            'label': 'Password',
            'value': 'PW-SECRET-1',
          },
        ],
      }),
    );
    final added = await core.addItem(vault, item);
    expect(zeroed(item), isTrue);
    final id = added['id']! as String;

    final view = await core.getItem(vault, id);
    expect(jsonEncode(view), isNot(contains('PW-SECRET-1')));
    expect(
      jsonEncode(
        await core.listItems(vault, folderId: folder['id'] as String),
      ),
      isNot(contains('PW-SECRET-1')),
    );
    expect(
      (await core.reveal(vault, id, 'p', 'value'))['value'],
      'PW-SECRET-1',
    );
    expect((await core.copy(vault, id, 'p', 'value'))['value'], 'PW-SECRET-1');

    final query = bytes('mail');
    final found = await core.search(vault, query);
    expect(zeroed(query), isTrue);
    expect(jsonEncode(found), contains(id));

    // A stale revision is refused and nothing is written.
    final rev = view['rev']! as String;
    await core.updateItem(
      vault,
      id,
      rev,
      bytes(
        jsonEncode(<String, Object?>{
          'name': 'Mail 2',
          'folderId': folder['id'],
          'fields': <Object?>[],
        }),
      ),
    );
    await expectLater(
      core.deleteItem(vault, id, rev),
      throwsVossken(VosskenError.conflict),
    );

    final preview = await core.deletePreview(vault, [folder['id']! as String]);
    expect(preview['itemsInside'], 1);
    await core.deleteRecords(vault, [folder['id']! as String]);
    await expectLater(
      core.getItem(vault, id),
      throwsVossken(VosskenError.notFound),
    );
    await core.close(vault);
  });

  test('biometric unlock with the master key', () async {
    final (:vault, :secretKey) = await newVault();
    final key = await core.biometricKey(vault, bytes(_password));
    expect(key, hasLength(32));
    expect(zeroed(key), isFalse);
    await core.lock(vault);
    final copy = Uint8List.fromList(key);
    await core.unlockWithMasterKey(vault, key, bytes(secretKey));
    expect(zeroed(key), isTrue);
    expect((await core.status(vault))['locked'], isFalse);

    // A changed password makes the old master key outdated.
    await core.changePassword(vault, bytes('$_password, changed'));
    await core.lock(vault);
    await expectLater(
      core.unlockWithMasterKey(vault, copy, bytes(secretKey)),
      throwsVossken(VosskenError.wrongPassword),
    );
    await core.close(vault);
  });

  test('backup, info and restore into a new vault', () async {
    final (:vault, :secretKey) = await newVault();
    await core.addFolder(vault, 'Kept');
    final backup = path('test.vossken-backup');
    final exported = await core.export(vault, backup);
    expect(exported['damaged'], isEmpty);
    expect((await core.backupInfo(vault, backup))['sameVault'], isTrue);
    await core.close(vault);
    expect((await core.backupInfo(null, backup))['sameVault'], isFalse);

    final restored = await core.restore(
      path('restored.vault'),
      backup,
      bytes(_password),
      bytes(secretKey),
    );
    final tree = jsonEncode(await core.listTree(restored.handle));
    expect(tree, contains('Kept'));
    expect((await core.importProgress(restored.handle))['active'], isFalse);
    await core.close(restored.handle);
  });

  test('calls that need no vault', () async {
    final pw = await core.generatePassword({
      'length': 24,
      'lower': true,
      'upper': true,
      'digits': true,
      'symbols': false,
    });
    expect(
      pw['password'],
      isA<String>().having((s) => s.length, 'length', 24),
    );
    final code = await core.totpPreview(bytes('JBSWY3DPEHPK3PXP'));
    expect(code['code'], matches(RegExp(r'^\d{6}$')));
    await expectLater(
      core.syncCheckServer('not a server', ''),
      throwsA(isA<VosskenException>()),
    );
  });

  test('sync status of a vault without sync', () async {
    final (:vault, secretKey: _) = await newVault();
    expect((await core.syncStatus(vault))['on'], isFalse);
    await expectLater(
      core.syncNow(vault, Uint8List(0)),
      throwsVossken(VosskenError.syncOff),
    );
    await core.close(vault);
  });
}
