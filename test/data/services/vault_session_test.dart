import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/services/vault_session.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/utils/result.dart';
import 'package:vossken_core/vossken_core.dart';

import '../../../testing/fakes/vossken_core_fake.dart';

const _internal = VosskenException(VosskenError.internal, 'Internal error');

Matcher _fails(VosskenError error) => isA<Error<Object?>>().having(
  (r) => r.error,
  'error',
  isA<VosskenException>().having((e) => e.error, 'code', error),
);

void main() {
  late VosskenCoreFake core;
  late VaultSession session;
  late List<VaultState> states;

  setUp(() {
    core = VosskenCoreFake();
    session = VaultSession(core: core);
    states = [];
    session.addListener(() => states.add(session.state));
  });

  Future<VaultHandle> newVault(String path) async =>
      (await core.create(path, utf8.encode('a password'))).handle;

  Future<VaultHandle> attach() async {
    final vault = await newVault('a');
    await session.attach(vault, unlocked: true);
    core.calls.clear();
    return vault;
  }

  test('attach closes the earlier vault', () async {
    await attach();
    await session.attach(await newVault('b'), unlocked: false);
    expect(session.state, VaultState.locked);
    expect(core.openHandles, 1);
  });

  group('lock', () {
    test('the state changes before the core is asked', () async {
      await attach();
      final locking = session.lock();
      expect(states.last, VaultState.locked);
      expect(await locking, isA<Ok<void>>());
      expect(core.calls, ['lock']);
    });

    test('closes the vault if the core cannot lock', () async {
      await attach();
      core.failNext['lock'] = _internal;
      expect(await session.lock(), isA<Ok<void>>());
      expect(core.openHandles, 0);
      expect(session.state, VaultState.locked);
    });

    test('keeps the handle for a retry if closing fails too', () async {
      await attach();
      core.failNext['lock'] = _internal;
      core.failNext['close'] = _internal;
      expect(await session.lock(), _fails(VosskenError.internal));
      expect(session.state, VaultState.locked);
      expect(await session.lock(), isA<Ok<void>>());
      expect(core.calls, ['lock', 'close', 'lock']);
    });

    test('wins over an unlock that was already running', () async {
      await attach();
      await session.lock();
      final lockCount = session.lockCount;
      await session.lock();
      session.markUnlocked(since: lockCount);
      expect(session.isUnlocked, isFalse);
    });

    test('wins over an unlock that ends while it runs', () async {
      await attach();
      await session.lock();
      final hold = core.holdNext['lock'] = Completer();
      final locking = session.lock();
      session.markUnlocked(since: session.lockCount);
      expect(session.isUnlocked, isFalse);
      hold.complete();
      await locking;
    });
  });

  group('close', () {
    test('ends without a vault', () async {
      await attach();
      expect(await session.close(), isA<Ok<void>>());
      expect(session.state, VaultState.none);
      expect(core.openHandles, 0);
    });

    test('a failure leaves the vault locked', () async {
      await attach();
      core.failNext['close'] = _internal;
      expect(await session.close(), _fails(VosskenError.internal));
      expect(session.state, VaultState.locked);
    });
  });

  group('run', () {
    test('without a vault', () async {
      expect(
        await session.run((core, vault) => core.status(vault)),
        _fails(VosskenError.invalidHandle),
      );
    });

    test('announces successful writes only', () async {
      await attach();
      var changes = 0;
      final subscription = session.changes.listen((_) => changes++);
      addTearDown(subscription.cancel);
      await session.run((_, _) async => 1);
      await session.run<int>((_, _) => throw _internal, writes: true);
      await session.run((_, _) async => 1, writes: true);
      await pumpEventQueue();
      expect(changes, 1);
    });

    test('malformed data is an internal error', () async {
      await attach();
      expect(
        await session.run<int>((_, _) async => int.parse('x')),
        _fails(VosskenError.internal),
      );
    });

    test('the state follows a core that locked itself', () async {
      final vault = await attach();
      await core.lock(vault);
      expect(
        await session.run((core, vault) => core.listTree(vault)),
        _fails(VosskenError.locked),
      );
      expect(session.state, VaultState.locked);
    });

    test('the state follows a core that lost the vault', () async {
      final vault = await attach();
      await core.close(vault);
      await session.run((core, vault) => core.status(vault));
      expect(session.state, VaultState.locked);
      core.calls.clear();
      await session.run((core, vault) => core.status(vault));
      expect(core.calls, isEmpty, reason: 'the handle is dropped');
    });

    test("an earlier session's error does not lock this one", () async {
      await attach();
      final late = Completer<int>();
      final call = session.run((_, _) => late.future);
      await session.lock();
      session.markUnlocked(since: session.lockCount);
      late.completeError(
        const VosskenException(VosskenError.locked, 'The vault is locked'),
      );
      expect(await call, _fails(VosskenError.locked));
      expect(session.isUnlocked, isTrue);
    });
  });

  group('runUnlocked', () {
    test('never asks the core while locked', () async {
      await attach();
      await session.lock();
      core.calls.clear();
      expect(
        await session.runUnlocked((core, vault) => core.listTree(vault)),
        _fails(VosskenError.locked),
      );
      expect(core.calls, isEmpty);
    });

    test('drops and wipes what a read returns after a lock', () async {
      await attach();
      final late = Completer<Uint8List>();
      final call = session.runUnlocked((_, _) => late.future);
      await session.lock();
      final key = Uint8List.fromList([1, 2, 3]);
      late.complete(key);
      expect(await call, _fails(VosskenError.locked));
      expect(key, [0, 0, 0]);
    });

    test('reports a write that ended after a lock', () async {
      await attach();
      final late = Completer<int>();
      final call = session.runUnlocked((_, _) => late.future, writes: true);
      await session.lock();
      late.complete(1);
      expect(await call, isA<Ok<int>>());
    });
  });

  test('dispose closes the vault; a later attach is closed too', () async {
    await attach();
    final other = await newVault('b');
    session.dispose();
    await session.attach(other, unlocked: true);
    await pumpEventQueue();
    expect(core.openHandles, 0);
  });
}
