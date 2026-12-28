import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_core/vossken_core.dart';
import 'package:vossken_keystore/vossken_keystore.dart';

import 'vossken_core_fake.dart';

/// A secure store in memory.
class TestKeystore extends Fake implements VosskenKeystore {
  final stored = <String, String>{};
  KeystoreErrorCode? readFails;
  bool saveFails = false;
  bool deleteFails = false;

  @override
  Future<void> save(String account, Uint8List secret) async {
    final value = utf8.decode(secret);
    secret.fillRange(0, secret.length, 0);
    if (saveFails) throw const KeystoreException(KeystoreErrorCode.unknown);
    stored[account] = value;
  }

  @override
  Future<Uint8List?> read(String account) async {
    if (readFails case final code?) throw KeystoreException(code);
    final value = stored[account];
    return value == null ? null : utf8.encode(value);
  }

  @override
  Future<void> delete(String account) async {
    if (deleteFails) throw const KeystoreException(KeystoreErrorCode.unknown);
    stored.remove(account);
  }
}

/// Adds sync to [VosskenCoreFake]. The server hands out a new refresh token,
/// `token-1`, `token-2` and so on, for every call that logs in.
class SyncCoreFake extends VosskenCoreFake {
  Json statusJson = {
    'on': true,
    'origin': 'https://vault.example.com',
    'pin': 'pin',
    'lastSeq': 1,
    'pending': 0,
    'quarantined': 0,
    'loginNeeded': false,
    'signedOut': false,
    'newDevices': 2,
  };
  Json result = {
    'added': 0,
    'updated': 0,
    'deleted': 0,
    'conflictCopies': 0,
    'editBeatDelete': 0,
    'repaired': 0,
    'skipped': 0,
    'quarantined': 0,
    'pushed': 0,
    'pending': 0,
    'serverReset': false,
    'withheld': 0,
    'rolledBack': 0,
  };
  VosskenError? fails;

  /// Holds [syncNow] until it completes.
  Completer<void>? gate;

  /// The refresh tokens that [syncNow] was given.
  final runs = <String>[];
  final requests = <String>[];
  final secrets = <Uint8List>[];
  var _running = 0;
  var mostRunning = 0;
  var _tokens = 0;

  String _take(Uint8List secret) {
    final value = utf8.decode(secret);
    secrets.add(secret);
    secret.fillRange(0, secret.length, 0);
    return value;
  }

  void _call(String name) {
    requests.add(name);
    if (fails case final error?) throw VosskenException(error, 'Test');
  }

  String _newToken() => 'token-${++_tokens}';

  @override
  Future<Json> syncStatus(VaultHandle vault) async => statusJson;

  @override
  Future<Json> syncNow(VaultHandle vault, Uint8List refreshToken) async {
    runs.add(_take(refreshToken));
    _running++;
    if (_running > mostRunning) mostRunning = _running;
    try {
      await gate?.future;
      if (fails case final error?) throw VosskenException(error, 'Test');
      return {...result, 'refreshToken': _newToken()};
    } finally {
      _running--;
    }
  }

  @override
  Future<Json> syncCheckServer(String url, String pin) async {
    _call('check $url $pin');
    return {'origin': url, 'pin': pin, 'api': 1};
  }

  @override
  Future<Json> syncEnable(
    VaultHandle vault,
    String url,
    String pin,
    Uint8List invite,
  ) async {
    _call('enable $url $pin ${_take(invite)}');
    statusJson = {...statusJson, 'on': true};
    return {'refreshToken': _newToken()};
  }

  @override
  Future<({VaultHandle handle, String refreshToken})> syncJoin(
    String path,
    String url,
    String pin,
    String vaultId,
    Uint8List password,
    Uint8List secretKey,
  ) async {
    _take(password);
    _take(secretKey);
    _call('join $vaultId');
    final created = await create(path, Uint8List(0));
    return (handle: created.handle, refreshToken: _newToken());
  }

  @override
  Future<void> syncDisable(
    VaultHandle vault, {
    required bool deleteFromServer,
  }) async {
    _call('disable $deleteFromServer');
    statusJson = {...statusJson, 'on': false};
  }

  @override
  Future<void> syncSetPin(VaultHandle vault, String pin) async =>
      _call('setPin $pin');

  @override
  Future<Json> syncRelogin(
    VaultHandle vault,
    Uint8List password,
    Uint8List secretKey,
  ) async {
    _take(password);
    _take(secretKey);
    _call('relogin');
    return {
      'refreshToken': _newToken(),
      'damaged': ['d1'],
    };
  }

  @override
  Future<Json> syncDevices(VaultHandle vault, Uint8List refreshToken) async {
    _call('devices ${_take(refreshToken)}');
    return {
      'devices': [
        {
          'deviceId': 'one',
          'name': 'Phone',
          'platform': 'android',
          'createdDay': '2026-01-02',
          'lastSeenDay': '2026-02-03',
          'revoked': false,
          'thisDevice': true,
        },
        {
          'deviceId': 'two',
          'name': null,
          'platform': null,
          'createdDay': '2026-01-02',
          'lastSeenDay': '2026-02-03',
          'revoked': false,
          'thisDevice': false,
        },
      ],
      'refreshToken': _newToken(),
    };
  }

  @override
  Future<Json> syncRevokeDevice(
    VaultHandle vault,
    String deviceId,
    Uint8List refreshToken,
  ) async {
    _call('revoke $deviceId ${_take(refreshToken)}');
    return {'refreshToken': _newToken()};
  }

  @override
  Future<void> syncRenameDevice(
    VaultHandle vault,
    String name,
    String platform,
  ) async => _call('rename $name $platform');

  @override
  Future<void> syncRemoveDevice(
    VaultHandle vault,
    String deviceId,
    String platform,
  ) async => _call('remove $deviceId $platform');

  @override
  Future<void> syncSignOut(VaultHandle vault) async => _call('signOut');

  @override
  Future<void> syncAckDevices(VaultHandle vault) async {
    _call('ack');
    statusJson = {...statusJson, 'newDevices': 0};
  }

  @override
  Future<void> syncRejoin(VaultHandle vault, Uint8List password) async {
    _take(password);
    _call('rejoin');
    statusJson = {...statusJson, 'signedOut': false};
  }
}
