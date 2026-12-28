import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/sync/sync_repository_local.dart';
import 'package:vossken_app/data/services/vault_path_service.dart';
import 'package:vossken_app/data/services/vault_session.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/sync/sync_device.dart';
import 'package:vossken_app/domain/models/sync/sync_phase.dart';
import 'package:vossken_app/domain/models/sync/sync_server.dart';
import 'package:vossken_app/domain/models/sync/sync_status.dart';
import 'package:vossken_app/utils/result.dart';
import 'package:vossken_core/vossken_core.dart' show FfiVosskenCore;
import 'package:vossken_keystore/vossken_keystore.dart';

import '../../../../testing/fakes/sync_fakes.dart';
import '../../../../testing/fakes/transfer_fakes.dart';

T value<T>(Result<T> result) => switch (result) {
  Ok(:final value) => value,
  Error(:final error) => fail('Failed with $error'),
};

Matcher failsWithCore(VosskenError error) => isA<Error<Object?>>().having(
  (r) => (r.error as VosskenException).error,
  'error',
  error,
);

final failsWithStore = isA<Error<Object?>>().having(
  (r) => (r.error as AppException).error,
  'error',
  AppError.syncLoginStoreFailed,
);

class SyncEnv {
  SyncEnv() {
    session = VaultSession(core: core);
    repository = SyncRepositoryLocal(
      session: session,
      keystore: keystore,
      vaultPathService: VaultPathService(
        paths: paths,
        temporaryDirectory: () async => Directory('unused'),
      ),
      platform: 'android',
      now: () => now,
    );
  }

  final core = SyncCoreFake();
  final keystore = TestKeystore();
  final paths = TestPaths('/unused');
  late final VaultSession session;
  late final SyncRepositoryLocal repository;
  DateTime now = DateTime(2026, 3, 4, 12);

  String? get token => keystore.stored[SyncRepositoryLocal.tokenAccount];
  set token(String? value) =>
      keystore.stored[SyncRepositoryLocal.tokenAccount] = value!;

  Future<void> attach({bool unlocked = true}) async {
    final created = await core.create('unused', Uint8List(0));
    if (!unlocked) await core.lock(created.handle);
    await session.attach(created.handle, unlocked: unlocked);
  }
}

/// Runs [body] with fake time, moved with [WidgetTester.pump].
void syncTest(
  String name,
  Future<void> Function(WidgetTester tester, SyncEnv env) body,
) => testWidgets(name, (tester) async {
  final env = SyncEnv();
  try {
    await body(tester, env);
  } finally {
    env.repository.dispose();
    env.session.dispose();
  }
});

const _server = SyncServer(
  origin: 'https://vault.example.com',
  pin: 'pin',
  api: 1,
);

void main() {
  const soon = SyncRepositoryLocal.changeDelay;
  const interval = SyncRepositoryLocal.interval;

  group('when runs start', () {
    syncTest('after an unlock', (tester, env) async {
      env.token = 'old';
      await env.attach();
      await tester.pump();
      expect(env.core.runs, ['old']);
      expect(env.token, 'token-1');
      expect(env.repository.phase, SyncPhase.idle);
      expect(env.repository.lastSyncedAt, env.now);
      expect(env.repository.status.newDevices, 2);
    });

    syncTest('never while sync is off', (tester, env) async {
      env.core.statusJson = {...env.core.statusJson, 'on': false};
      await env.attach();
      env.session.notifyChanged();
      await tester.pump(interval);
      expect(env.repository.phase, SyncPhase.off);
      expect(env.core.runs, isEmpty);
    });

    syncTest('once, shortly after the last local change', (
      tester,
      env,
    ) async {
      await env.attach();
      await tester.pump();
      env.session.notifyChanged();
      await tester.pump(const Duration(seconds: 1));
      env.session.notifyChanged();
      await tester.pump(const Duration(seconds: 1));
      expect(env.core.runs, hasLength(1));
      await tester.pump(soon);
      expect(env.core.runs, hasLength(2));
    });

    syncTest('not for what a run changed itself', (tester, env) async {
      env.core.result = {...env.core.result, 'added': 1};
      var changes = 0;
      final subscription = env.session.changes.listen((_) => changes++);
      await env.attach();
      await tester.pump();
      await tester.pump(soon);
      expect(changes, 1);
      expect(env.core.runs, hasLength(1));
      unawaited(subscription.cancel());
    });

    syncTest('again for an edit made during a run', (tester, env) async {
      final gate = env.core.gate = Completer();
      await env.attach();
      await tester.pump();
      env.session.notifyChanged();
      await tester.pump();
      gate.complete();
      await tester.pump();
      await tester.pump(soon);
      expect(env.core.runs, hasLength(2));
    });

    syncTest('at the interval, only in the foreground', (tester, env) async {
      await env.attach();
      await tester.pump();
      await tester.pump(interval);
      expect(env.core.runs, hasLength(2));

      env.repository.setForeground(false);
      await tester.pump(interval * 3);
      expect(env.core.runs, hasLength(2));

      env.repository.setForeground(true);
      await tester.pump();
      expect(env.core.runs, hasLength(2), reason: 'The last one was recent');

      env.repository.setForeground(false);
      env.now = env.now.add(interval);
      env.repository.setForeground(true);
      await tester.pump();
      expect(env.core.runs, hasLength(3));
    });

    syncTest('never two at once', (tester, env) async {
      final gate = env.core.gate = Completer();
      await env.attach();
      await tester.pump();
      final waiting = [
        env.repository.syncNow(),
        env.repository.syncNow(),
      ];
      final devices = env.repository.devices();
      await tester.pump();
      expect(env.core.runs, hasLength(1));
      expect(env.core.requests, isEmpty);

      gate.complete();
      await Future.wait(waiting);
      value(await devices);
      expect(env.core.runs, ['', 'token-1']);
      expect(env.core.requests, ['devices token-2']);
      expect(env.token, 'token-3');
      expect(env.core.mostRunning, 1);
    });
  });

  group('lock', () {
    syncTest('stops the timers', (tester, env) async {
      await env.attach();
      await tester.pump();
      env.session.notifyChanged();
      await tester.pump();
      await env.session.lock();
      await tester.pump(interval * 2);
      expect(env.core.runs, hasLength(1));
      expect(env.repository.phase, SyncPhase.unknown);
      expect(
        await env.repository.syncNow(),
        failsWithCore(VosskenError.locked),
      );
      expect(env.repository.phase, SyncPhase.unknown);
    });

    syncTest('during a run still stores the new login', (tester, env) async {
      env.token = 'old';
      final gate = env.core.gate = Completer();
      await env.attach();
      await tester.pump();
      await env.session.lock();
      gate.complete();
      await tester.pump();
      expect(env.token, 'token-1');
      expect(env.repository.phase, SyncPhase.unknown);
    });

    syncTest('that ends a run is not a problem', (tester, env) async {
      final gate = env.core.gate = Completer();
      await env.attach();
      await tester.pump();
      await env.session.lock();
      env.core.fails = VosskenError.locked;
      gate.complete();
      await tester.pump();
      expect(env.repository.phase, SyncPhase.unknown);
      expect(env.repository.problem, isNull);
    });
  });

  group('failed runs', () {
    syncTest('a network problem is tried again', (tester, env) async {
      env.core.fails = VosskenError.network;
      await env.attach();
      await tester.pump();
      expect(env.repository.phase, SyncPhase.idle);
      expect(env.repository.problem, isA<VosskenException>());
      env.core.fails = null;
      await tester.pump(interval);
      expect(env.repository.problem, isNull);
      expect(env.core.runs, hasLength(2));
    });

    for (final (error, phase) in [
      (VosskenError.loginNeeded, SyncPhase.loginNeeded),
      (VosskenError.serverIdentityChanged, SyncPhase.identityChanged),
      (VosskenError.tampered, SyncPhase.stopped),
      (VosskenError.syncOff, SyncPhase.off),
      (VosskenError.signedOut, SyncPhase.signedOut),
    ]) {
      syncTest('${error.name} waits for the user', (tester, env) async {
        env.core.fails = error;
        await env.attach();
        await tester.pump();
        expect(env.repository.phase, phase);
        env.session.notifyChanged();
        await tester.pump(interval);
        expect(env.core.runs, hasLength(1));
      });
    }

    syncTest('signed out deletes the login', (tester, env) async {
      env.token = 'old';
      env.core.fails = VosskenError.signedOut;
      await env.attach();
      await tester.pump();
      expect(env.token, isNull);
      expect(env.repository.status.signedOut, isTrue);
    });

    syncTest('a server that hides changes is reported', (tester, env) async {
      env.core.result = {...env.core.result, 'withheld': 1};
      await env.attach();
      await tester.pump();
      expect(env.repository.lastResult!.serverMisbehaved, isTrue);
    });
  });

  group('secure store', () {
    syncTest('nothing is sent if reading fails', (tester, env) async {
      env.keystore.readFails = KeystoreErrorCode.accessDenied;
      env.token = 'old';
      await env.attach();
      await tester.pump();
      expect(env.core.runs, isEmpty);
      expect(env.token, 'old');
      expect(env.repository.phase, SyncPhase.idle);
      expect(
        (env.repository.problem! as AppException).error,
        AppError.syncLoginStoreFailed,
      );
    });

    syncTest('an unreadable login is deleted', (tester, env) async {
      env.keystore.readFails = KeystoreErrorCode.keyUnusable;
      env.token = 'old';
      await env.attach();
      await tester.pump();
      expect(env.core.runs, isEmpty);
      expect(env.token, isNull);
    });

    syncTest('a used login is deleted if saving the new one fails', (
      tester,
      env,
    ) async {
      env.keystore.saveFails = true;
      env.token = 'old';
      await env.attach();
      expect(await env.repository.syncNow(), failsWithStore);
      expect(env.token, isNull);
      expect(env.repository.phase, SyncPhase.idle);
      expect(env.repository.problem, isNotNull);
      expect(env.repository.lastSyncedAt, isNotNull);
    });

    syncTest('a run that ends after forget stores nothing', (
      tester,
      env,
    ) async {
      env.token = 'old';
      final gate = env.core.gate = Completer();
      await env.attach();
      await tester.pump();
      value(await env.repository.forget());
      gate.complete();
      await tester.pump();
      expect(env.token, isNull);
      expect(env.repository.phase, SyncPhase.off);
      expect(env.repository.lastResult, isNull);
    });
  });

  group('turning on and off', () {
    syncTest('check, then enable', (tester, env) async {
      env.core.statusJson = {...env.core.statusJson, 'on': false};
      await env.attach();
      await tester.pump();
      expect(
        value(await env.repository.checkServer(_server.origin, 'pin')),
        _server,
      );
      final invite = utf8.encode('invite');
      value(await env.repository.enable(_server, invite, deviceName: ' Me '));
      await tester.pump();
      expect(invite, everyElement(0));
      expect(env.core.requests, [
        'check https://vault.example.com pin',
        'enable https://vault.example.com pin invite',
        'rename Me android',
      ]);
      expect(env.core.runs, ['token-1']);
      expect(env.repository.phase, SyncPhase.idle);
    });

    syncTest('enable reports a login that was not stored', (
      tester,
      env,
    ) async {
      env.core.statusJson = {...env.core.statusJson, 'on': false};
      env.keystore.saveFails = true;
      await env.attach();
      await tester.pump();
      expect(
        await env.repository.enable(_server, Uint8List(0)),
        failsWithStore,
      );
      expect(env.repository.status.on, isTrue);
      expect(env.token, isNull);
    });

    syncTest('join opens the vault, then syncs once', (tester, env) async {
      final (password, secretKey) = (utf8.encode('pw'), utf8.encode('sk'));
      value(
        await env.repository.join(_server, ' id ', password, secretKey),
      );
      await tester.pump();
      expect(env.session.isUnlocked, isTrue);
      expect([...password, ...secretKey], everyElement(0));
      expect(env.core.requests, ['join id', 'rename  android']);
      expect(env.core.runs, ['token-1']);
    });

    syncTest('join never replaces a vault', (tester, env) async {
      await env.attach(unlocked: false);
      final password = utf8.encode('pw');
      expect(
        await env.repository.join(_server, 'id', password, Uint8List(0)),
        failsWithCore(VosskenError.conflict),
      );
      expect(password, everyElement(0));
      expect(env.core.requests, isEmpty);
    });

    syncTest('disable deletes the login; a failure keeps it', (
      tester,
      env,
    ) async {
      await env.attach();
      await tester.pump();
      env.core.fails = VosskenError.network;
      await env.repository.disable(deleteFromServer: true);
      expect(env.token, 'token-1');
      env.core.fails = null;
      value(await env.repository.disable(deleteFromServer: false));
      expect(env.token, isNull);
      expect(env.repository.phase, SyncPhase.off);
    });

    syncTest('a new pin starts sync again', (tester, env) async {
      env.core.fails = VosskenError.serverIdentityChanged;
      await env.attach();
      await tester.pump();
      env.core.fails = null;
      value(await env.repository.setPin('new'));
      await tester.pump();
      expect(env.core.runs, hasLength(2));
      expect(env.repository.phase, SyncPhase.idle);
    });
  });

  group('relogin and rejoin', () {
    syncTest('relogin starts sync again', (tester, env) async {
      env.core.fails = VosskenError.loginNeeded;
      await env.attach();
      await tester.pump();
      env.core.fails = null;
      final password = utf8.encode('pw');
      expect(value(await env.repository.relogin(password)), ['d1']);
      await tester.pump();
      expect(password, everyElement(0));
      expect(env.core.runs, ['', 'token-1']);
      expect(env.repository.phase, SyncPhase.idle);
    });

    syncTest('relogin unlocks a locked vault', (tester, env) async {
      await env.attach(unlocked: false);
      final secretKey = utf8.encode('sk');
      value(
        await env.repository.relogin(utf8.encode('pw'), secretKey: secretKey),
      );
      await tester.pump();
      expect(secretKey, everyElement(0));
      expect(env.session.isUnlocked, isTrue);
      expect(env.token, isNotNull);
    });

    syncTest('a failed relogin keeps the vault locked', (tester, env) async {
      await env.attach(unlocked: false);
      env.core.fails = VosskenError.wrongPassword;
      expect(
        await env.repository.relogin(utf8.encode('pw')),
        failsWithCore(VosskenError.wrongPassword),
      );
      expect(env.session.isUnlocked, isFalse);
    });

    syncTest('rejoin drops the old login', (tester, env) async {
      env.core.statusJson = {...env.core.statusJson, 'signedOut': true};
      env.token = 'old';
      await env.attach();
      await tester.pump();
      expect(env.repository.phase, SyncPhase.signedOut);
      expect(env.core.runs, isEmpty);

      env.core.fails = VosskenError.wrongPassword;
      expect(
        await env.repository.rejoin(utf8.encode('pw')),
        failsWithCore(VosskenError.wrongPassword),
      );
      expect(env.token, 'old');

      env.core.fails = null;
      value(await env.repository.rejoin(utf8.encode('pw')));
      await tester.pump();
      expect(env.core.runs, ['']);
      expect(env.token, 'token-1');
      expect(env.repository.phase, SyncPhase.idle);
    });
  });

  group('devices', () {
    syncTest('listing and signing out replace the login', (
      tester,
      env,
    ) async {
      await env.attach();
      await tester.pump();
      final devices = value(await env.repository.devices());
      expect(devices.map((d) => d.canSignOut), [false, true]);
      expect(devices.first.lastSeenDay, DateTime.utc(2026, 2, 3));
      expect(devices.last.name, isNull);
      value(await env.repository.revokeDevice('two'));
      expect(env.core.runs, hasLength(2), reason: 'syncs before it lists');
      expect(env.core.requests, ['devices token-2', 'revoke two token-3']);
      expect(env.token, 'token-4');
      expect(env.core.secrets.expand((s) => s), everyElement(0));
    });

    syncTest('without the server there is no list', (tester, env) async {
      await env.attach();
      await tester.pump();
      env.core.fails = VosskenError.network;
      expect(await env.repository.devices(), isA<Error<List<SyncDevice>>>());
      expect(env.core.requests, isEmpty);
    });

    syncTest('a new name is uploaded soon', (tester, env) async {
      await env.attach();
      await tester.pump();
      value(await env.repository.renameDevice(' Phone '));
      await tester.pump(soon);
      expect(env.core.requests, ['rename Phone android']);
      expect(env.core.runs, hasLength(2));
    });

    syncTest('a removed device is uploaded soon', (tester, env) async {
      await env.attach();
      await tester.pump();
      value(await env.repository.removeDevice('two'));
      await tester.pump(soon);
      expect(env.core.requests, ['remove two android']);
      expect(env.core.runs, hasLength(2));
    });

    syncTest('signs this device out', (tester, env) async {
      await env.attach();
      await tester.pump();
      value(await env.repository.signOutThisDevice());
      expect(env.core.requests, ['signOut']);
    });

    syncTest('acknowledging updates the status', (tester, env) async {
      await env.attach();
      await tester.pump();
      value(await env.repository.acknowledgeDevices());
      expect(env.repository.status.newDevices, 0);
    });

    syncTest('the suggested name is the model, cut to size', (
      tester,
      env,
    ) async {
      env.paths.model = 'x' * 50;
      expect(value(await env.repository.defaultDeviceName()), 'x' * 40);
      env.paths.fails = true;
      expect(
        await env.repository.defaultDeviceName(),
        isA<Error<String>>(),
      );
    });
  });

  test('reads the status of the real core, without a server', () async {
    final root = await Directory.systemTemp.createTemp('vossken_sync_test_');
    addTearDown(() => root.delete(recursive: true));
    final session = VaultSession(core: await FfiVosskenCore.load());
    final repository = SyncRepositoryLocal(
      session: session,
      keystore: TestKeystore(),
      vaultPathService: VaultPathService(paths: TestPaths(root.path)),
    );
    final created = await session.core.create(
      '${root.path}/test.vault',
      utf8.encode('correct horse battery staple'),
    );
    await session.attach(created.handle, unlocked: true);
    expect(value(await repository.refreshStatus()), SyncStatus.off);
    expect(repository.phase, SyncPhase.off);
    expect(
      await repository.syncNow(),
      failsWithCore(VosskenError.syncOff),
    );
    repository.dispose();
    await session.close();
    session.dispose();
  }, testOn: 'mac-os');
}
