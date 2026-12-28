import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/session/session_repository_local.dart';
import 'package:vossken_app/data/services/file_service.dart';
import 'package:vossken_app/data/services/vault_path_service.dart';
import 'package:vossken_app/data/services/vault_session.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/fakes/vossken_core_fake.dart';

const _path = '/vault/test.vault';
const _password = 'a test password';
const _internal = VosskenException(VosskenError.internal, 'Internal error');

Uint8List _bytes(String s) => utf8.encode(s);

bool _zeroed(Uint8List b) => b.every((x) => x == 0);

Matcher _fails(VosskenError error) => isA<Error<Object?>>().having(
  (r) => r.error,
  'error',
  isA<VosskenException>().having((e) => e.error, 'code', error),
);

T _value<T>(Result<T> result) => (result as Ok<T>).value;

class _Paths implements VaultPathService {
  var available = true;

  @override
  Future<Result<String>> vaultFilePath() async => available
      ? const Result.ok(_path)
      : const Result.error(AppException(AppError.storageUnavailable));

  @override
  Object? noSuchMethod(Invocation invocation) =>
      super.noSuchMethod(invocation);
}

/// The vault files the fake core holds.
class _Files implements FileService {
  _Files(this.core);

  final VosskenCoreFake core;
  final deleted = <String>[];
  var failDelete = false;

  @override
  Future<Result<bool>> exists(String path) async =>
      Result.ok(core.hasVault(path));

  @override
  Future<Result<void>> deleteFile(String path) async {
    if (failDelete) return const Result.error(_internal);
    deleted.add(path);
    core.deleteVaultFile(path);
    return const Result.ok(null);
  }

  @override
  Object? noSuchMethod(Invocation invocation) =>
      super.noSuchMethod(invocation);
}

void main() {
  late VosskenCoreFake core;
  late _Paths paths;
  late _Files files;
  late VaultSession vaultSession;
  late SessionRepositoryLocal repository;

  void start() {
    vaultSession = VaultSession(core: core);
    repository = SessionRepositoryLocal(
      session: vaultSession,
      vaultPathService: paths,
      fileService: files,
    );
  }

  setUp(() {
    core = VosskenCoreFake();
    paths = _Paths();
    files = _Files(core);
    start();
  });

  Future<void> create() async {
    _value(await repository.create(_bytes(_password)));
    core.calls.clear();
  }

  Future<Result<Object?>> unlock([String password = _password]) =>
      repository.unlock(
        _bytes(password),
        _bytes(VosskenCoreFake.secretKey),
      );

  group('load', () {
    test('no vault', () async {
      expect(_value(await repository.load()), VaultState.none);
    });

    test('opens the vault of an earlier run, locked', () async {
      await create();
      start();
      expect(repository.state, VaultState.unknown);
      expect(_value(await repository.load()), VaultState.locked);
      expect(core.calls, ['open']);
      expect(await unlock(), isA<Ok<Object?>>());
      expect(core.calls.where((c) => c == 'open'), hasLength(1));
    });

    test('a vault that cannot be opened is locked; unlock retries', () async {
      await create();
      start();
      core.failNext['open'] = _internal;
      expect(await repository.load(), _fails(VosskenError.internal));
      expect(repository.state, VaultState.locked);
      expect(await unlock(), isA<Ok<Object?>>());
    });

    test('vaultExists leaves the state alone', () async {
      expect(_value(await repository.vaultExists()), isFalse);
      expect(repository.state, VaultState.unknown);
    });
  });

  group('create', () {
    test('unlocks, returns the Secret Key, zeroes the password', () async {
      final password = _bytes(_password);
      final states = <VaultState>[];
      repository.addListener(() => states.add(repository.state));
      expect(
        _value(await repository.create(password)),
        VosskenCoreFake.secretKey,
      );
      expect(_zeroed(password), isTrue);
      expect(states, [VaultState.unlocked]);
    });

    test('without storage the core is never asked', () async {
      paths.available = false;
      final password = _bytes(_password);
      expect(await repository.create(password), isA<Error<String>>());
      expect(_zeroed(password), isTrue);
      expect(core.calls, isEmpty);
    });
  });

  group('unlock', () {
    setUp(create);

    test('a wrong password leaves it locked and zeroes both', () async {
      await repository.lock();
      final password = _bytes('wrong');
      final secretKey = _bytes(VosskenCoreFake.secretKey);
      expect(
        await repository.unlock(password, secretKey),
        _fails(VosskenError.wrongPassword),
      );
      expect(_zeroed(password) && _zeroed(secretKey), isTrue);
      expect(repository.state, VaultState.locked);
      expect(await unlock(), isA<Ok<Object?>>());
    });

    test('a lock while it runs wins', () async {
      await repository.lock();
      final hold = core.holdNext['unlock'] = Completer();
      final unlocking = unlock();
      await pumpEventQueue();
      expect(await repository.lock(), isA<Ok<void>>());
      hold.complete();
      expect(await unlocking, _fails(VosskenError.locked));
      expect(repository.state, VaultState.locked);
    });

    test('a lock right after the core unlocked wins', () async {
      await repository.lock();
      core.calls.clear();
      final unlocking = unlock();
      final hold = Completer<void>();
      while (!core.calls.contains('unlock')) {
        await Future<void>.value();
      }
      core.holdNext['status'] = hold;
      await pumpEventQueue();
      await repository.lock();
      hold.complete();
      expect(await unlocking, _fails(VosskenError.locked));
      expect(repository.state, VaultState.locked);
    });

    test('a failure after the core unlocked locks it again', () async {
      await repository.lock();
      core.calls.clear();
      final unlocking = unlock();
      while (!core.calls.contains('unlock')) {
        await Future<void>.value();
      }
      core.failNext['status'] = _internal;
      expect(await unlocking, _fails(VosskenError.internal));
      expect(repository.state, VaultState.locked);
      expect(core.calls.last, 'lock');
      expect(await unlock(), isA<Ok<Object?>>());
    });

    test('is refused while unlocked', () async {
      expect(await unlock(), _fails(VosskenError.invalidArgument));
      expect(core.calls, isEmpty);
    });
  });

  test('changing the password checks the current one first', () async {
    await create();
    final current = _bytes('wrong');
    final next = _bytes('another password');
    expect(
      await repository.changePassword(current, next),
      _fails(VosskenError.wrongPassword),
    );
    expect(_zeroed(current) && _zeroed(next), isTrue);
    expect(core.calls, ['verifyPassword']);

    final changed = await repository.changePassword(
      _bytes(_password),
      _bytes('another password'),
    );
    expect(changed, isA<Ok<void>>());
    await repository.lock();
    expect(await unlock(), _fails(VosskenError.wrongPassword));
    expect(await unlock('another password'), isA<Ok<Object?>>());
  });

  group('biometrics', () {
    setUp(create);

    test('the key unlocks and is zeroed', () async {
      final key = _value(await repository.biometricKey(_bytes(_password)));
      await repository.lock();
      final secretKey = _bytes(VosskenCoreFake.secretKey);
      expect(
        await repository.unlockWithMasterKey(key, secretKey),
        isA<Ok<Object?>>(),
      );
      expect(_zeroed(key) && _zeroed(secretKey), isTrue);
      expect(repository.isUnlocked, isTrue);
    });

    test('an outdated key is refused', () async {
      final key = _value(await repository.biometricKey(_bytes(_password)));
      await repository.changePassword(_bytes(_password), _bytes('new one'));
      await repository.lock();
      expect(
        await repository.unlockWithMasterKey(
          key,
          _bytes(VosskenCoreFake.secretKey),
        ),
        _fails(VosskenError.wrongPassword),
      );
    });

    test('no key while locked; the password is zeroed', () async {
      await repository.lock();
      core.calls.clear();
      final password = _bytes(_password);
      expect(
        await repository.biometricKey(password),
        _fails(VosskenError.locked),
      );
      expect(_zeroed(password), isTrue);
      expect(core.calls, isEmpty);
    });

    test('binding and vault id are the same while locked', () async {
      final binding = _value(await repository.biometricBinding());
      final id = _value(await repository.vaultId());
      expect(binding, 'vault:$id|bio-unlock|device-1|v1');
      await repository.lock();
      expect(_value(await repository.biometricBinding()), binding);
      expect(_value(await repository.vaultId()), id);
    });
  });

  group('outside changes', () {
    late int changes;

    setUp(() async {
      await create();
      changes = 0;
      final subscription = vaultSession.changes.listen((_) => changes++);
      addTearDown(subscription.cancel);
    });

    test('are announced once', () async {
      expect(_value(await repository.checkOutsideChanges()), isFalse);
      core.changeMark++;
      expect(_value(await repository.checkOutsideChanges()), isTrue);
      expect(_value(await repository.checkOutsideChanges()), isFalse);
      await pumpEventQueue();
      expect(changes, 1);
    });

    test('from before an unlock are not news', () async {
      await repository.lock();
      core.changeMark++;
      expect(_value(await repository.checkOutsideChanges()), isFalse);
      await unlock();
      expect(_value(await repository.checkOutsideChanges()), isFalse);
      expect(changes, 0);
    });
  });

  group('deleteVault', () {
    setUp(create);

    test('needs the right password', () async {
      final password = _bytes('wrong');
      var isVerified = false;
      expect(
        await repository.deleteVault(
          password,
          onVerified: () async => isVerified = true,
        ),
        _fails(VosskenError.wrongPassword),
      );
      expect(isVerified, isFalse);
      expect(_zeroed(password), isTrue);
      expect(files.deleted, isEmpty);
      expect(repository.isUnlocked, isTrue);
    });

    test('closes the vault, then deletes it with its side files', () async {
      expect(
        await repository.deleteVault(
          _bytes(_password),
          onVerified: () async => core.calls.add('onVerified'),
        ),
        isA<Ok<void>>(),
      );
      expect(core.calls, ['verifyPassword', 'onVerified', 'close']);
      expect(files.deleted, [
        _path,
        '$_path-wal',
        '$_path-shm',
        '$_path-journal',
      ]);
      expect(repository.state, VaultState.none);
    });

    test('deletes nothing if the vault cannot be closed', () async {
      core.failNext['close'] = _internal;
      expect(
        await repository.deleteVault(_bytes(_password)),
        _fails(VosskenError.internal),
      );
      expect(files.deleted, isEmpty);
      expect(repository.state, VaultState.locked);
    });

    test('a vault that is still there is locked, not gone', () async {
      files.failDelete = true;
      expect(
        await repository.deleteVault(_bytes(_password)),
        isA<Error<void>>(),
      );
      expect(repository.state, VaultState.locked);
    });
  });
}
