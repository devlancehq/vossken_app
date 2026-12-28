/// Small secrets in the system's secure store.
library;

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart';

import 'src/messages.g.dart';

/// Why a call failed. Callers fail closed on all of them.
enum KeystoreErrorCode {
  /// This device or build has no usable secure store.
  unavailable,

  /// The system refused access, for example while the device is locked.
  accessDenied,

  /// The stored data has the wrong shape.
  corrupted,

  /// Something is stored, but it can't be opened on this device any more.
  keyUnusable,

  unknown,
}

class KeystoreException implements Exception {
  const KeystoreException(this.code);

  final KeystoreErrorCode code;

  @override
  String toString() => 'KeystoreException(${code.name})';
}

class VosskenKeystore {
  VosskenKeystore({@visibleForTesting KeystoreHostApi? api})
    : _api = api ?? KeystoreHostApi();

  final KeystoreHostApi _api;

  /// Saves or replaces the secret of [account]. [secret] is zeroed when the
  /// call ends, whether it succeeds or not.
  Future<void> save(String account, Uint8List secret) async {
    try {
      await _guard(() => _api.save(account, secret));
    } finally {
      secret.fillRange(0, secret.length, 0);
    }
  }

  /// The secret of [account], or null if none is stored. The caller zeroes it.
  Future<Uint8List?> read(String account) async {
    final stored = await _guard(() => _api.read(account));
    // The channel may hand over a read-only view, which can't be zeroed.
    return stored == null ? null : Uint8List.fromList(stored);
  }

  Future<void> delete(String account) => _guard(() => _api.delete(account));

  /// Deletes everything this app keeps in the secure store. On iOS and macOS
  /// that includes the items other plugins put in the shared access group.
  Future<void> deleteAll() => _guard(_api.deleteAll);

  /// Whether [markInstall] was called since the app was installed.
  ///
  /// Keychain items outlive an uninstall, so on iOS and macOS an unmarked
  /// install may find items of an earlier one. Always true on Android, where
  /// nothing is left behind.
  Future<bool> isInstallMarked() => _guard(_api.isInstallMarked);

  Future<void> markInstall() => _guard(_api.markInstall);

  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PlatformException catch (e) {
      throw KeystoreException(
        KeystoreErrorCode.values.asNameMap()[e.code] ??
            KeystoreErrorCode.unknown,
      );
    }
  }
}
