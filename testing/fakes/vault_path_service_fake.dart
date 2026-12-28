import 'package:vossken_app/data/services/vault_path_service.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/utils/result.dart';

/// Puts every file in [root].
class VaultPathServiceFake implements VaultPathService {
  VaultPathServiceFake(this.root);

  final String root;
  bool fails = false;

  String get settingsPath => '$root/settings.json';
  String get biometricStatePath => '$root/biometric.json';
  String get passkeysUsedPath => '$root/passkeys-used.json';
  String get assetLinksCachePath => '$root/assetlinks-cache.json';
  String get savedAppLinksPath => '$root/app-links-saved.json';
  String get cachePath => '$root/cache';

  @override
  Future<Result<String>> vaultFilePath() => _path('$root/vault/vossken.vault');

  @override
  Future<Result<String>> settingsFilePath() => _path(settingsPath);

  @override
  Future<Result<String>> biometricStateFilePath() => _path(biometricStatePath);

  @override
  Future<Result<String>> passkeysUsedFilePath() => _path(passkeysUsedPath);

  @override
  Future<Result<String>> assetLinksCacheFilePath() =>
      _path(assetLinksCachePath);

  @override
  Future<Result<String>> savedAppLinksFilePath() => _path(savedAppLinksPath);

  @override
  Future<Result<String>> cacheDirectory() => _path(cachePath);

  @override
  Future<Result<String>> deviceModel() => _path('Test device');

  Future<Result<String>> _path(String value) async => fails
      ? const Result.error(AppException(AppError.storageUnavailable))
      : Result.ok(value);
}
