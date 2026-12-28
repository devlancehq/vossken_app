import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/services/vault_path_service.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/utils/result.dart';
import 'package:vossken_paths/vossken_paths.dart';

void main() {
  late _PathsFake paths;
  late VaultPathService service;

  setUp(() {
    paths = _PathsFake();
    service = VaultPathService(
      paths: paths,
      temporaryDirectory: () async => Directory('/tmp/app/'),
    );
  });

  for (final directory in ['/data/files/vault', '/data/files/vault/']) {
    test('files around $directory', () async {
      paths.directory = directory;
      expect(
        await service.vaultFilePath(),
        _ok('/data/files/vault/vossken.vault'),
      );
      expect(
        await service.settingsFilePath(),
        _ok('/data/files/settings.json'),
      );
      expect(
        await service.biometricStateFilePath(),
        _ok('/data/files/biometric.json'),
      );
      expect(
        await service.passkeysUsedFilePath(),
        _ok('/data/files/passkeys-used.json'),
      );
      expect(
        await service.assetLinksCacheFilePath(),
        _ok('/data/files/assetlinks-cache.json'),
      );
      expect(
        await service.savedAppLinksFilePath(),
        _ok('/data/files/app-links-saved.json'),
      );
    });
  }

  test('the cache directory has no trailing slash', () async {
    expect(await service.cacheDirectory(), _ok('/tmp/app'));
  });

  test('the device model is trimmed and at most 40 characters', () async {
    paths.model = ' Pixel 9 ';
    expect(await service.deviceModel(), _ok('Pixel 9'));
    paths.model = '${'A' * 39}😀B';
    expect(await service.deviceModel(), _ok('${'A' * 39}😀'));
  });

  test('a missing or unusable directory is an error', () async {
    paths.directory = '';
    expect(await service.vaultFilePath(), _unavailable);
    paths.directory = '/vault';
    expect(await service.settingsFilePath(), _unavailable);
    paths.error = const VaultPathException(
      VaultPathErrorCode.appGroupNotConfigured,
    );
    expect(await service.vaultFilePath(), _unavailable);
    expect(await service.deviceModel(), _unavailable);
    service = VaultPathService(
      paths: paths,
      temporaryDirectory: () => throw const FileSystemException(),
    );
    expect(await service.cacheDirectory(), _unavailable);
  });
}

Matcher _ok(String value) =>
    isA<Ok<String>>().having((ok) => ok.value, 'value', value);

final _unavailable = isA<Error<String>>().having(
  (result) => (result.error as AppException).error,
  'error',
  AppError.storageUnavailable,
);

class _PathsFake implements VosskenPaths {
  String directory = '/data/files/vault';
  String model = '';
  VaultPathException? error;

  @override
  Future<String> vaultDirectory() async =>
      error == null ? directory : throw error!;

  @override
  Future<String> deviceModel() async => error == null ? model : throw error!;
}
