import 'dart:typed_data';

import 'package:vossken_keystore/vossken_keystore.dart';

class VosskenKeystoreFake implements VosskenKeystore {
  final stored = <String, Uint8List>{};
  bool isMarked = false;

  /// Every call fails with this code while it is set.
  KeystoreErrorCode? error;

  @override
  Future<void> save(String account, Uint8List secret) async {
    final copy = Uint8List.fromList(secret);
    secret.fillRange(0, secret.length, 0);
    _check();
    stored[account] = copy;
  }

  @override
  Future<Uint8List?> read(String account) async {
    _check();
    final secret = stored[account];
    return secret == null ? null : Uint8List.fromList(secret);
  }

  @override
  Future<void> delete(String account) async {
    _check();
    stored.remove(account);
  }

  @override
  Future<void> deleteAll() async {
    _check();
    stored.clear();
  }

  @override
  Future<bool> isInstallMarked() async {
    _check();
    return isMarked;
  }

  @override
  Future<void> markInstall() async {
    _check();
    isMarked = true;
  }

  void _check() {
    if (error case final code?) throw KeystoreException(code);
  }
}
