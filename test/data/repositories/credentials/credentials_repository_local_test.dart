import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/credentials/credentials_repository_local.dart';
import 'package:vossken_app/data/services/file_service.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/credentials/provider_status.dart';
import 'package:vossken_app/utils/result.dart';
import 'package:vossken_credentials/vossken_credentials.dart';

import '../../../../testing/fakes/vault_path_service_fake.dart';
import '../../../../testing/fakes/vossken_credentials_fake.dart';

void main() {
  late VosskenCredentialsFake credentials;
  late VaultPathServiceFake paths;
  late CredentialsRepositoryLocal repository;

  setUp(() {
    credentials = VosskenCredentialsFake();
    final root = Directory.systemTemp.createTempSync('credentials');
    addTearDown(() => root.deleteSync(recursive: true));
    paths = VaultPathServiceFake(root.path);
    repository = CredentialsRepositoryLocal(
      credentials: credentials,
      fileService: const FileService(),
      vaultPathService: paths,
    );
    addTearDown(repository.dispose);
  });

  test('refresh notifies only when the status changed', () async {
    var notified = 0;
    repository.addListener(() => notified++);
    await repository.refresh();
    expect(repository.status, const ProviderStatus());
    expect(notified, 0);

    credentials.statusValue = const CredentialsStatus(
      supported: true,
      passwordsEnabled: true,
      passkeysEnabled: false,
      passkeysSupported: true,
      outdatedSystem: '13',
    );
    await repository.refresh();
    await repository.refresh();
    expect(
      repository.status,
      const ProviderStatus(
        supported: true,
        passwordsEnabled: true,
        passkeysSupported: true,
        outdatedSystem: '13',
      ),
    );
    expect(notified, 1);
  });

  test('opens the system settings, or reports that it can not', () async {
    expect(await repository.openSystemSettings(), isA<Ok<void>>());
    credentials.canOpenSettings = false;
    expect(
      await repository.openSystemSettings(),
      _error(AppError.systemSettingsUnavailable),
    );
  });

  test('reads when a passkey was last used', () async {
    expect(await repository.passkeyLastUsed('item', 'field'), _lastUsed(null));

    final file = File(paths.passkeysUsedPath)
      ..writeAsStringSync('{"format":1,"passkeys":{"item/field":1000}}');
    expect(
      await repository.passkeyLastUsed('item', 'field'),
      _lastUsed(DateTime.fromMillisecondsSinceEpoch(1000, isUtc: true)),
    );
    expect(await repository.passkeyLastUsed('item', 'other'), _lastUsed(null));

    for (final damaged in [
      '{',
      '[]',
      '{"format":2,"passkeys":{"item/field":1000}}',
      '{"format":1,"passkeys":{"item/field":"x"}}',
      '{"format":1,"passkeys":{"item/field":9000000000000000000}}',
    ]) {
      file.writeAsStringSync(damaged);
      expect(
        await repository.passkeyLastUsed('item', 'field'),
        _lastUsed(null),
        reason: damaged,
      );
    }
  });

  test('forgets used passkeys and known apps', () async {
    final files = [
      File(paths.passkeysUsedPath)..writeAsStringSync('{}'),
      File(paths.assetLinksCachePath)..writeAsStringSync('{}'),
      File(paths.savedAppLinksPath)..writeAsStringSync('{}'),
    ];
    expect(await repository.forget(), isA<Ok<void>>());
    expect(files.any((file) => file.existsSync()), isFalse);
    expect(await repository.forget(), isA<Ok<void>>());

    paths.fails = true;
    expect(await repository.forget(), _error(AppError.storageUnavailable));
  });
}

Matcher _lastUsed(DateTime? time) =>
    isA<Ok<DateTime?>>().having((result) => result.value, 'value', time);

Matcher _error(AppError error) => isA<Error<Object?>>().having(
  (result) => (result.error as AppException).error,
  'error',
  error,
);
