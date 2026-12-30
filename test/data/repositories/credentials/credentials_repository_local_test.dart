import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/credentials/credentials_repository_local.dart';
import 'package:vossken_app/data/services/file_service.dart';
import 'package:vossken_app/data/services/vault_session.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/credentials/provider_status.dart';
import 'package:vossken_app/utils/result.dart';
import 'package:vossken_credentials/vossken_credentials.dart';

import '../../../../testing/fakes/vault_path_service_fake.dart';
import '../../../../testing/fakes/vossken_core_fake.dart';
import '../../../../testing/fakes/vossken_credentials_fake.dart';

void main() {
  late VosskenCredentialsFake credentials;
  late VaultPathServiceFake paths;
  late CredentialsRepositoryLocal repository;

  late VosskenCoreFake core;
  late VaultSession session;

  setUp(() {
    credentials = VosskenCredentialsFake();
    core = VosskenCoreFake();
    session = VaultSession(core: core);
    addTearDown(session.dispose);
    final root = Directory.systemTemp.createTempSync('credentials');
    addTearDown(() => root.deleteSync(recursive: true));
    paths = VaultPathServiceFake(root.path);
    repository = CredentialsRepositoryLocal(
      session: session,
      credentials: credentials,
      fileService: const FileService(),
      vaultPathService: paths,
    );
    addTearDown(repository.dispose);
  });

  group('suggested accounts', () {
    const on = CredentialsStatus(
      supported: true,
      passwordsEnabled: true,
      passkeysEnabled: true,
      passkeysSupported: true,
    );

    Future<void> add(String name) => session.runUnlocked(
      (core, vault) => core.addItem(
        vault,
        utf8.encode(jsonEncode({'name': name, 'fields': <Object>[]})),
      ),
      writes: true,
    );

    Future<void> open({bool unlocked = true}) async {
      final created = await core.create('test', utf8.encode('a password'));
      await session.attach(created.handle, unlocked: unlocked);
    }

    List<Object?> names() => [
      for (final login in credentials.accounts?['logins'] as List? ?? const [])
        (login as Map)['username'],
    ];

    test('are never shared without asking', () async {
      await open();
      await add('Mail');
      await repository.refresh();
      await pumpEventQueue();
      expect(core.calls, isNot(contains('credIdentities')));
      expect(credentials.shares, 0);
    });

    test('follow the vault and stay while it is locked', () async {
      await open();
      await add('Mail');
      expect(
        await repository.setSuggestAccounts(enabled: true),
        isA<Ok<void>>(),
      );
      expect(names(), ['Mail']);
      await add('Shop');
      await pumpEventQueue();
      expect(names(), ['Mail', 'Shop']);

      await session.lock();
      await pumpEventQueue();
      expect(names(), ['Mail', 'Shop']);

      expect(
        await repository.setSuggestAccounts(enabled: false),
        isA<Ok<void>>(),
      );
      expect(credentials.accounts, isNull);
    });

    test('are shared after unlocking', () async {
      await repository.setSuggestAccounts(enabled: true);
      expect(credentials.shares, 0);
      await open();
      await pumpEventQueue();
      expect(credentials.shares, 1);
    });

    test('are shared once for many changes', () async {
      await open();
      await repository.setSuggestAccounts(enabled: true);
      final hold = core.holdNext['credIdentities'] = Completer<void>();
      for (var i = 0; i < 20; i++) {
        await add('Item $i');
      }
      hold.complete();
      await pumpEventQueue();
      expect(credentials.shares, lessThanOrEqualTo(3));
      expect(names(), hasLength(20));
    });

    test('are gone after turning it off during a share', () async {
      await open();
      await repository.setSuggestAccounts(enabled: true);
      final hold = core.holdNext['credIdentities'] = Completer<void>();
      await add('Mail');
      await pumpEventQueue();
      final off = repository.setSuggestAccounts(enabled: false);
      hold.complete();
      await off;
      await pumpEventQueue();
      expect(credentials.accounts, isNull);
    });

    test('are there after turning it off and on again at once', () async {
      await open();
      await repository.setSuggestAccounts(enabled: true);
      final hold = core.holdNext['credIdentities'] = Completer<void>();
      await add('Mail');
      await pumpEventQueue();
      await add('Shop');
      await pumpEventQueue();
      final changes = [
        repository.setSuggestAccounts(enabled: false),
        repository.setSuggestAccounts(enabled: true),
      ];
      hold.complete();
      await Future.wait(changes);
      expect(names(), ['Mail', 'Shop']);
    });

    test('say when the system refuses, and change nothing', () async {
      await open();
      credentials.takesAccounts = false;
      expect(
        await repository.setSuggestAccounts(enabled: true),
        _error(AppError.suggestionsNotTurnedOn),
      );
      credentials.takesAccounts = true;
      await add('Mail');
      await pumpEventQueue();
      expect(credentials.shares, 0);

      await repository.setSuggestAccounts(enabled: true);
      credentials.takesAccounts = false;
      expect(
        await repository.setSuggestAccounts(enabled: false),
        _error(AppError.suggestionsNotTurnedOff),
      );
      expect(names(), ['Mail']);
    });

    test('are shared again when the system takes them', () async {
      await open();
      await repository.setSuggestAccounts(enabled: true);
      credentials
        ..takesAccounts = false
        ..statusValue = on;
      await add('Mail');
      await pumpEventQueue();
      expect(names(), isEmpty);
      credentials.takesAccounts = true;
      await repository.refresh();
      await pumpEventQueue();
      expect(names(), ['Mail']);
    });

    test('left over from before are removed', () async {
      credentials
        ..accounts = {}
        ..statusValue = on;
      await repository.refresh();
      await pumpEventQueue();
      expect(credentials.accounts, isNull);
    });

    test('are forgotten with the vault', () async {
      await open();
      await repository.setSuggestAccounts(enabled: true);
      expect(credentials.accounts, isNotNull);
      expect(await repository.forget(), isA<Ok<void>>());
      expect(credentials.accounts, isNull);

      await repository.setSuggestAccounts(enabled: true);
      credentials.takesAccounts = false;
      expect(
        await repository.forget(),
        _error(AppError.suggestionsNotTurnedOff),
      );
    });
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
