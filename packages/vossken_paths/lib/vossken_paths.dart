/// Where the vault file lives.
library;

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart';

import 'src/messages.g.dart';

enum VaultPathErrorCode {
  /// iOS and macOS: the build has no App Group.
  appGroupNotConfigured,

  /// The directory couldn't be created, protected or kept out of backups.
  failed,
}

class VaultPathException implements Exception {
  const VaultPathException(this.code);

  final VaultPathErrorCode code;

  @override
  String toString() => 'VaultPathException(${code.name})';
}

class VosskenPaths {
  VosskenPaths({@visibleForTesting PathsHostApi? api})
    : _api = api ?? PathsHostApi();

  final PathsHostApi _api;

  /// Absolute path of the vault directory, created if missing.
  ///
  /// iOS and macOS use the App Group container, so extensions can reach it.
  /// Protection and backup exclusion are applied and read back on every call,
  /// and any doubt is an error. On Android it is app-private storage, which
  /// the app's manifest has to keep out of backups.
  Future<String> vaultDirectory() => _guard(_api.vaultDirectory);

  /// The device's model, such as "Pixel 9", "iPhone" or "Mac". Never the name
  /// the user gave the device.
  Future<String> deviceModel() => _guard(_api.deviceModel);

  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PlatformException catch (e) {
      throw VaultPathException(
        VaultPathErrorCode.values.asNameMap()[e.code] ??
            VaultPathErrorCode.failed,
      );
    }
  }
}
