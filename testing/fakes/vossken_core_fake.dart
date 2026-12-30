import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:vossken_core/vossken_core.dart';

/// An in-memory [VosskenCore] for app tests, with no library and no files.
///
/// It covers the vault lifecycle, items, folders and the generator. Like the
/// real core it zeroes every secret buffer it is given and keeps hidden
/// values out of item views. Calls it doesn't cover throw
/// [UnimplementedError]; add them when a test needs them.
class VosskenCoreFake implements VosskenCore {
  /// The Secret Key [create] returns.
  static const secretKey = 'V1-TEST-TEST-TEST-TEST-TEST-TEST-TEST';

  /// The names of the calls made so far.
  final calls = <String>[];

  /// The next call with this name throws the error, once.
  final failNext = <String, Exception>{};

  /// The next call with this name returns only when the completer completes.
  final holdNext = <String, Completer<void>>{};

  /// Counts up when another process writes to the vault file.
  var changeMark = 1;

  /// What [generatePassword] was last asked for.
  Json? generatorOptions;

  /// Vault files by path.
  final _files = <String, _Vault>{};
  final _open = <int, _OpenVault>{};
  var _nextHandle = 1;
  var _nextId = 1;
  var _clock = DateTime.utc(2030);

  /// Whether there is a vault file at [path].
  bool hasVault(String path) => _files.containsKey(path);

  void deleteVaultFile(String path) => _files.remove(path);

  int get openHandles => _open.length;

  /// Adds a passkey to an item, as another program would.
  String addPasskey(VaultHandle vault, String itemId) {
    final item = _item(_unlocked(vault), itemId);
    final id = _id('field');
    item.fields.add({
      'id': id,
      'kind': 'passkey',
      'label': 'Passkey',
      'rpId': 'example.com',
    });
    _touch(item);
    return id;
  }

  // Helpers.

  static String _take(Uint8List b) {
    final s = utf8.decode(b);
    b.fillRange(0, b.length, 0);
    return s;
  }

  static Never _fail(VosskenError error, String message) =>
      throw VosskenException(error, message);

  String _id(String prefix) => '$prefix-${_nextId++}';

  Future<void> _call(String name) async {
    calls.add(name);
    final error = failNext.remove(name);
    if (error != null) throw error;
    await holdNext.remove(name)?.future;
  }

  _OpenVault _handle(VaultHandle h) =>
      _open[h.id] ??
      _fail(VosskenError.invalidHandle, 'This vault is not open');

  _Vault _unlocked(VaultHandle h) {
    final open = _handle(h);
    if (open.locked) _fail(VosskenError.locked, 'The vault is locked');
    return open.vault;
  }

  void _touch(_Record record) {
    record
      ..revision += 1
      ..modifiedAt = _clock = _clock.add(const Duration(seconds: 1));
  }

  void _checkRev(_Record record, String rev) {
    if (record.rev != rev) {
      _fail(
        VosskenError.conflict,
        'This entry was changed elsewhere. Reload and try again.',
      );
    }
  }

  static Never _notFound() =>
      _fail(VosskenError.notFound, 'The entry was not found');

  static _Item _item(_Vault v, String id) => switch (v.records[id]) {
    final _Item item => item,
    _ => _notFound(),
  };

  static _Folder _folder(_Vault v, String id) => switch (v.records[id]) {
    final _Folder folder => folder,
    _ => _notFound(),
  };

  static Json _field(_Item item, String id) => item.fields.firstWhere(
    (f) => f['id'] == id,
    orElse: _notFound,
  );

  static List<_Record> _childrenOf(_Vault v, String? parentId) =>
      v.records.values.where((r) => r.parentId == parentId).toList()
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  /// Everything below [id].
  static List<_Record> _below(_Vault v, String id) => [
    for (final child in _childrenOf(v, id)) ...[
      child,
      if (child is _Folder) ..._below(v, child.id),
    ],
  ];

  static Json _counts(Iterable<_Record> records) => {
    'folders': records.whereType<_Folder>().length,
    'items': records.whereType<_Item>().length,
  };

  // Vault lifecycle.

  @override
  Future<Json> version() async => {
    'abi': libvosskenAbi,
    'format': 1,
    'kdf': 'argon2id',
    'aead': 'xchacha20poly1305',
  };

  @override
  Future<({VaultHandle handle, String secretKey})> create(
    String path,
    Uint8List password,
  ) async {
    final pw = _take(password);
    await _call('create');
    if (hasVault(path)) {
      _fail(VosskenError.invalidArgument, 'A vault already exists here');
    }
    final vault = _files[path] = _Vault(_id('vault'), pw);
    final h = _nextHandle++;
    _open[h] = _OpenVault(vault)..locked = false;
    return (handle: VaultHandle(h), secretKey: secretKey);
  }

  @override
  Future<VaultHandle> open(String path) async {
    await _call('open');
    final vault =
        _files[path] ??
        _fail(
          VosskenError.ioError,
          'The vault file could not be read or written',
        );
    final h = _nextHandle++;
    _open[h] = _OpenVault(vault);
    return VaultHandle(h);
  }

  @override
  Future<Json> status(VaultHandle vault) async {
    await _call('status');
    final open = _handle(vault);
    return {
      'locked': open.locked,
      'vaultId': open.vault.id,
      'deviceId': 'device-1',
      'changeMark': changeMark,
    };
  }

  @override
  Future<Json> unlock(
    VaultHandle vault,
    Uint8List password,
    Uint8List secretKey,
  ) {
    final pw = _take(password);
    final sk = _take(secretKey);
    return _unlock('unlock', vault, sk, (v) => pw == v.password);
  }

  @override
  Future<Json> unlockWithMasterKey(
    VaultHandle vault,
    Uint8List masterKey,
    Uint8List secretKey,
  ) {
    final key = String.fromCharCodes(masterKey);
    masterKey.fillRange(0, masterKey.length, 0);
    final sk = _take(secretKey);
    return _unlock(
      'unlockWithMasterKey',
      vault,
      sk,
      (v) => key == String.fromCharCodes(_masterKey(v)),
    );
  }

  /// A lock that comes while this waits wins, as in the real core.
  Future<Json> _unlock(
    String name,
    VaultHandle vault,
    String secretKey,
    bool Function(_Vault vault) matches,
  ) async {
    final open = _handle(vault);
    final locks = open.locks;
    await _call(name);
    if (!open.locked) {
      _fail(VosskenError.invalidArgument, 'The vault is already unlocked');
    }
    if (open.locks != locks) {
      _fail(VosskenError.locked, 'The vault is locked');
    }
    if (secretKey != VosskenCoreFake.secretKey || !matches(open.vault)) {
      _wrongPassword();
    }
    open.locked = false;
    return {'damaged': <String>[]};
  }

  static Never _wrongPassword() => _fail(
    VosskenError.wrongPassword,
    'The password or Secret Key is wrong',
  );

  @override
  Future<void> lock(VaultHandle vault) async {
    await _call('lock');
    _handle(vault)
      ..locked = true
      ..locks += 1;
  }

  @override
  Future<void> close(VaultHandle vault) async {
    await _call('close');
    _handle(vault).locks++;
    _open.remove(vault.id);
  }

  @override
  Future<Json> damaged(VaultHandle vault) async {
    await _call('damaged');
    _unlocked(vault);
    return {'damaged': <String>[]};
  }

  @override
  Future<void> verifyPassword(VaultHandle vault, Uint8List password) async {
    final pw = _take(password);
    await _call('verifyPassword');
    if (pw != _unlocked(vault).password) _wrongPassword();
  }

  @override
  Future<void> changePassword(VaultHandle vault, Uint8List newPassword) async {
    final pw = _take(newPassword);
    await _call('changePassword');
    _unlocked(vault).password = pw;
  }

  @override
  Future<Uint8List> biometricKey(VaultHandle vault, Uint8List password) async {
    await verifyPassword(vault, password);
    await _call('biometricKey');
    return _masterKey(_unlocked(vault));
  }

  static Uint8List _masterKey(_Vault v) => Uint8List.fromList(
    utf8.encode(v.password.padRight(32, '.')).sublist(0, 32),
  );

  // Items.

  @override
  Future<Json> generatePassword(Json options) async {
    await _call('generatePassword');
    generatorOptions = options;
    return {
      'password': options['mode'] == 'passphrase'
          ? 'Test-words-only-1'
          : 'x' * (options['length']! as int),
    };
  }

  @override
  Future<Json> addItem(VaultHandle vault, Uint8List item) async {
    final json = jsonDecode(_take(item)) as Json;
    await _call('addItem');
    final v = _unlocked(vault);
    final parentId = json['folderId'] as String?;
    if (parentId != null) _folder(v, parentId);
    final added = _Item(_id('item'), json['name']! as String, parentId)
      ..fields = _fields(json, const []);
    _touch(added);
    added.createdAt = added.modifiedAt;
    v.records[added.id] = added;
    return {'id': added.id};
  }

  @override
  Future<Json> updateItem(
    VaultHandle vault,
    String id,
    String rev,
    Uint8List item,
  ) async {
    final json = jsonDecode(_take(item)) as Json;
    await _call('updateItem');
    final stored = _item(_unlocked(vault), id);
    _checkRev(stored, rev);
    final removed = json['removeReadOnly'] as List<Object?>? ?? const [];
    stored
      ..fields = [
        ..._fields(json, stored.fields),
        for (final f in stored.fields)
          if (f['kind'] == 'passkey' && !removed.contains(f['id'])) f,
      ]
      ..name = json['name']! as String
      ..parentId = json['folderId'] as String?;
    _touch(stored);
    return {};
  }

  /// The fields to store. Values with several parts are stored flat, next to
  /// the id, kind and label.
  List<Json> _fields(Json item, List<Json> stored) => [
    for (final field in (item['fields']! as List<Object?>).cast<Json>())
      {
        'id': field['id'] ?? _id('field'),
        'kind': field['kind'],
        'label': field['label'],
        'hidden': field['hidden'] ?? false,
        for (final part in _partsOf(field['kind']! as String))
          part: _newValue(field, part, stored),
      },
  ];

  static Object? _newValue(Json field, String part, List<Json> stored) {
    final kept = field['keepParts'] as List<Object?>? ?? const [];
    if (field['keep'] == true || kept.contains(part)) {
      return stored.firstWhere(
        (f) => f['id'] == field['id'] && f['kind'] == field['kind'],
        orElse: () => _fail(
          VosskenError.invalidArgument,
          'There is no stored value to keep for this field',
        ),
      )[part];
    }
    final parts = field[field['kind']];
    return parts is Json ? parts[part] ?? '' : field[part] ?? '';
  }

  static List<String> _partsOf(String kind) => switch (kind) {
    'key' => const ['value', 'fileName'],
    'totp' => const ['secret', 'issuer', 'account'],
    'passkey' => const ['rpId'],
    _ => const ['value'],
  };

  static const _hiddenKinds = {'password', 'pin', 'walletWords', 'key'};

  static bool _isHidden(Json field, String part) => part == 'value'
      ? field['hidden'] == true || _hiddenKinds.contains(field['kind'])
      : part == 'secret';

  /// The item as views show it: hidden values left out.
  @override
  Future<Json> getItem(VaultHandle vault, String id) async {
    await _call('getItem');
    final item = _item(_unlocked(vault), id);
    return {
      'id': id,
      'rev': item.rev,
      'name': item.name,
      'folderId': item.parentId,
      'createdAt': item.createdAt.toIso8601String(),
      'unsupported': false,
      'icon': item.icon,
      'fields': [
        for (final f in item.fields)
          {
            'id': f['id'],
            'kind': f['kind'],
            'label': f['label'],
            'hidden': _hiddenKinds.contains(f['kind']) || f['hidden'] == true,
            'readOnly': f['kind'] == 'passkey',
            'unknown': false,
            if (f['kind'] == 'totp')
              'info': {'algorithm': 'SHA1', 'digits': 6, 'period': 30},
            'parts': {
              for (final part in _partsOf(f['kind']! as String))
                part: {
                  'hidden': _isHidden(f, part),
                  'revealable': true,
                  'copyable': !const {
                    'walletWords',
                    'passkey',
                  }.contains(f['kind']),
                  if (!_isHidden(f, part)) 'value': f[part],
                  if (f[part] == '') 'empty': true,
                },
            },
          },
      ],
    };
  }

  @override
  Future<Json> deleteItem(VaultHandle vault, String id, String rev) async {
    await _call('deleteItem');
    final v = _unlocked(vault);
    _checkRev(_item(v, id), rev);
    v.records.remove(id);
    return {};
  }

  @override
  Future<Json> duplicateItem(VaultHandle vault, String id, String name) async {
    await _call('duplicateItem');
    final v = _unlocked(vault);
    final item = _item(v, id);
    final copied = item.fields.where((f) => f['kind'] != 'passkey');
    final copy = _Item(_id('item'), name, item.parentId)
      ..fields = [
        for (final f in copied) {...f, 'id': _id('field')},
      ];
    _touch(copy);
    copy.createdAt = copy.modifiedAt;
    v.records[copy.id] = copy;
    return {
      'id': copy.id,
      'skippedPasskeys': item.fields.length - copied.length,
      'skippedUnknown': 0,
    };
  }

  @override
  Future<Json> reveal(
    VaultHandle vault,
    String itemId,
    String fieldId,
    String part,
  ) async {
    await _call('reveal');
    return _value(vault, itemId, fieldId, part);
  }

  @override
  Future<Json> copy(
    VaultHandle vault,
    String itemId,
    String fieldId,
    String part,
  ) async {
    await _call('copy');
    final item = _item(_unlocked(vault), itemId);
    if (_field(item, fieldId)['kind'] == 'walletWords') {
      _fail(VosskenError.invalidArgument, "This value can't be copied");
    }
    return _value(vault, itemId, fieldId, part);
  }

  Json _value(VaultHandle vault, String itemId, String fieldId, String part) {
    final field = _field(_item(_unlocked(vault), itemId), fieldId);
    return {'value': field[part]};
  }

  @override
  Future<Json> totpCode(
    VaultHandle vault,
    String itemId,
    String fieldId,
  ) async {
    await _call('totpCode');
    _field(_item(_unlocked(vault), itemId), fieldId);
    return {'code': '123456', 'remaining': 20};
  }

  @override
  Future<Json> totpPreview(Uint8List value) async {
    final text = _take(value);
    await _call('totpPreview');
    if (text.contains('!')) {
      _fail(VosskenError.invalidArgument, 'The 2FA secret is not valid');
    }
    return {'code': '654321', 'remaining': 10};
  }

  // Folders, lists and search.

  /// Only the items' names, as proof of which state of the vault was read.
  @override
  Future<Json> credIdentities(VaultHandle vault) async {
    await _call('credIdentities');
    return {
      'logins': [
        for (final item in _unlocked(vault).records.values.whereType<_Item>())
          {'itemId': item.id, 'username': item.name},
      ],
      'passkeys': <Json>[],
    };
  }

  @override
  Future<Json> listTree(VaultHandle vault) async {
    await _call('listTree');
    final v = _unlocked(vault);
    final rows = <Json>[];
    void add(String? parentId, int depth) {
      for (final f in _childrenOf(v, parentId).whereType<_Folder>()) {
        rows.add({
          'id': f.id,
          'name': f.name,
          'parentId': f.parentId,
          'depth': depth,
          'items': _childrenOf(v, f.id).whereType<_Item>().length,
          'allItems': _below(v, f.id).whereType<_Item>().length,
          'rev': f.rev,
        });
        add(f.id, depth + 1);
      }
    }

    add(null, 0);
    return {'folders': rows};
  }

  @override
  Future<Json> listItems(VaultHandle vault, {String? folderId}) async {
    await _call('listItems');
    final v = _unlocked(vault);
    if (folderId != null) _folder(v, folderId);
    return _summaries(_childrenOf(v, folderId).whereType<_Item>());
  }

  @override
  Future<Json> search(VaultHandle vault, Uint8List query) async {
    final text = _take(query).trim().toLowerCase();
    await _call('search');
    return _summaries(
      _unlocked(vault).records.values.whereType<_Item>().where(
        (item) => item.name.toLowerCase().contains(text),
      ),
    );
  }

  /// This fake has no sync, so there are none.
  @override
  Future<Json> listConflicts(VaultHandle vault) async {
    await _call('listConflicts');
    _unlocked(vault);
    return {'conflicts': <Json>[]};
  }

  static Json _summaries(Iterable<_Item> items) => {
    'items': [
      for (final item in items)
        {
          'id': item.id,
          'name': item.name,
          'subtitle': '',
          'unsupported': false,
          'rev': item.rev,
          'icon': item.icon,
          'createdAt': item.createdAt.toIso8601String(),
          'modifiedAt': item.modifiedAt.toIso8601String(),
        },
    ],
  };

  void _checkName(_Vault v, String name, String? parentId, [String? self]) {
    final taken = _childrenOf(v, parentId).whereType<_Folder>().any(
      (f) => f.id != self && f.name.toLowerCase() == name.toLowerCase(),
    );
    if (taken) {
      _fail(
        VosskenError.invalidArgument,
        'A folder with this name already exists here',
      );
    }
  }

  @override
  Future<Json> addFolder(
    VaultHandle vault,
    String name, {
    String? parentId,
  }) async {
    await _call('addFolder');
    final v = _unlocked(vault);
    if (parentId != null) _folder(v, parentId);
    _checkName(v, name, parentId);
    final folder = _Folder(_id('folder'), name, parentId);
    _touch(folder);
    v.records[folder.id] = folder;
    return {'id': folder.id};
  }

  @override
  Future<Json> renameFolder(
    VaultHandle vault,
    String id,
    String rev,
    String name,
  ) async {
    await _call('renameFolder');
    final v = _unlocked(vault);
    final folder = _folder(v, id);
    _checkRev(folder, rev);
    _checkName(v, name, folder.parentId, id);
    folder.name = name;
    _touch(folder);
    return {};
  }

  void _checkMove(_Vault v, _Record record, String? targetId) {
    if (targetId != null) _folder(v, targetId);
    if (record is! _Folder) return;
    final inside = _below(v, record.id).any((r) => r.id == targetId);
    if (record.id == targetId || inside) {
      _fail(
        VosskenError.invalidArgument,
        "A folder can't be moved into itself",
      );
    }
    _checkName(v, record.name, targetId, record.id);
  }

  @override
  Future<Json> move(
    VaultHandle vault,
    String id,
    String rev, {
    String? parentId,
  }) async {
    await _call('move');
    final v = _unlocked(vault);
    final record = v.records[id] ?? _notFound();
    _checkRev(record, rev);
    _checkMove(v, record, parentId);
    record.parentId = parentId;
    _touch(record);
    return {};
  }

  @override
  Future<Json> folderStats(VaultHandle vault, String id) async {
    await _call('folderStats');
    final v = _unlocked(vault);
    return _counts([_folder(v, id), ..._below(v, id)]);
  }

  @override
  Future<Json> deleteFolder(VaultHandle vault, String id) async {
    await _call('deleteFolder');
    final v = _unlocked(vault);
    final removed = [_folder(v, id), ..._below(v, id)];
    for (final r in removed) {
      v.records.remove(r.id);
    }
    return _counts(removed);
  }

  // Multi-select.

  /// The selected records that aren't inside another selected folder.
  static List<_Record> _topMost(_Vault v, List<String> ids) {
    if (ids.isEmpty) _fail(VosskenError.invalidArgument, 'Select something');
    final selected = [for (final id in ids) v.records[id] ?? _notFound()];
    final inside = {
      for (final r in selected)
        if (r is _Folder) ..._below(v, r.id),
    };
    return [
      for (final r in selected)
        if (!inside.contains(r)) r,
    ];
  }

  @override
  Future<Json> moveRecords(
    VaultHandle vault,
    List<String> ids, {
    String? targetFolderId,
  }) async {
    await _call('moveRecords');
    final v = _unlocked(vault);
    final moved = [
      for (final r in _topMost(v, ids))
        if (r.parentId != targetFolderId) r,
    ];
    for (final r in moved) {
      _checkMove(v, r, targetFolderId);
    }
    for (final r in moved) {
      r.parentId = targetFolderId;
      _touch(r);
    }
    return _counts(moved);
  }

  @override
  Future<Json> deletePreview(VaultHandle vault, List<String> ids) async {
    await _call('deletePreview');
    return _selection(_unlocked(vault), ids).json;
  }

  @override
  Future<Json> deleteRecords(VaultHandle vault, List<String> ids) async {
    await _call('deleteRecords');
    final v = _unlocked(vault);
    final (:json, :records) = _selection(v, ids);
    for (final r in records) {
      v.records.remove(r.id);
    }
    return json;
  }

  static ({Json json, List<_Record> records}) _selection(
    _Vault v,
    List<String> ids,
  ) {
    final top = _topMost(v, ids);
    final folders = top.whereType<_Folder>().toList();
    final inside = [for (final f in folders) ..._below(v, f.id)];
    final itemsInside = inside.whereType<_Item>().length;
    return (
      records: [...top, ...inside],
      json: {
        'folders': folders.length,
        'folderNames': [for (final f in folders) f.name],
        'subfolders': inside.whereType<_Folder>().length,
        'items': top.whereType<_Item>().length + itemsInside,
        'itemsInside': itemsInside,
      },
    );
  }

  @override
  Object? noSuchMethod(Invocation invocation) => throw UnimplementedError(
    'VosskenCoreFake does not cover ${invocation.memberName}',
  );
}

class _Vault {
  _Vault(this.id, this.password);

  final String id;
  String password;
  final records = <String, _Record>{};
}

class _OpenVault {
  _OpenVault(this.vault);

  final _Vault vault;
  bool locked = true;
  int locks = 0;
}

sealed class _Record {
  _Record(this.id, this.name, this.parentId);

  final String id;
  String name;
  String? parentId;
  int revision = 0;
  late DateTime modifiedAt;

  String get rev => '$id@$revision';
}

class _Folder extends _Record {
  _Folder(super.id, super.name, super.parentId);
}

class _Item extends _Record {
  _Item(super.id, super.name, super.parentId);

  List<Json> fields = [];
  late DateTime createdAt;

  String get icon =>
      fields.isEmpty ? 'label' : fields.first['kind']! as String;
}
