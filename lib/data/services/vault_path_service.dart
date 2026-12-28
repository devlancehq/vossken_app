import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:vossken_paths/vossken_paths.dart';

import '../../domain/errors.dart';
import '../../utils/result.dart';

/// Where the app's files live. Paths can hold a user name, so never log them.
class VaultPathService {
  VaultPathService({
    VosskenPaths? paths,
    this._temporaryDirectory = getTemporaryDirectory,
  }) : _paths = paths ?? VosskenPaths();

  static const _maxModelLength = 40;

  final VosskenPaths _paths;
  final Future<Directory> Function() _temporaryDirectory;

  Future<Result<String>> vaultFilePath() => _run(
    () async => '${_trimSlash(await _paths.vaultDirectory())}/vossken.vault',
  );

  Future<Result<String>> settingsFilePath() => _besideVault('settings.json');

  Future<Result<String>> biometricStateFilePath() =>
      _besideVault('biometric.json');

  /// When passkeys were last used on this device. The core library writes it.
  Future<Result<String>> passkeysUsedFilePath() =>
      _besideVault('passkeys-used.json');

  /// Which apps belong to which websites. The core library writes it.
  Future<Result<String>> assetLinksCacheFilePath() =>
      _besideVault('assetlinks-cache.json');

  /// Which app links were saved on this device before the app was checked. The
  /// core library writes it.
  Future<Result<String>> savedAppLinksFilePath() =>
      _besideVault('app-links-saved.json');

  /// For short-lived files, such as a backup on its way to a file picker.
  Future<Result<String>> cacheDirectory() =>
      _run(() async => _trimSlash((await _temporaryDirectory()).path));

  /// Used as the default device name, so it is cut to a name's length.
  Future<Result<String>> deviceModel() => _run(() async {
    final model = (await _paths.deviceModel()).trim();
    return String.fromCharCodes(model.runes.take(_maxModelLength)).trim();
  });

  /// The vault directory holds only the core's files, so the app's own go
  /// next to it.
  Future<Result<String>> _besideVault(String name) => _run(() async {
    final directory = _trimSlash(await _paths.vaultDirectory());
    final end = directory.lastIndexOf('/');
    if (end <= 0) throw const FormatException('No parent directory');
    return '${directory.substring(0, end)}/$name';
  });

  static String _trimSlash(String path) {
    final trimmed = path.endsWith('/')
        ? path.substring(0, path.length - 1)
        : path;
    if (trimmed.isEmpty) throw const FormatException('Empty path');
    return trimmed;
  }

  static Future<Result<String>> _run(Future<String> Function() body) async {
    try {
      return Result.ok(await body());
    } on Exception {
      return const Result.error(AppException(AppError.storageUnavailable));
    }
  }
}
