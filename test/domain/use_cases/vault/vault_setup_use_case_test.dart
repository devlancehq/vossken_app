import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/sync/sync_server.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/domain/use_cases/vault/leftover_keys_use_case.dart';
import 'package:vossken_app/domain/use_cases/vault/vault_setup_use_case.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/fakes/repositories/backup_repository_fake.dart';
import '../../../../testing/fakes/repositories/secret_key_repository_fake.dart';
import '../../../../testing/fakes/repositories/session_repository_fake.dart';
import '../../../../testing/fakes/repositories/sync_repository_fake.dart';

const _server = SyncServer(origin: 'https://a.example', pin: 'pin', api: 1);
const _storeFailed = AppException(AppError.secureStoreFailed);

Matcher _appError(AppError error) => isA<Error<Object?>>().having(
  (result) => result.error,
  'error',
  isA<AppException>().having((e) => e.error, 'error', error),
);

void main() {
  late List<String> log;
  late SessionRepositoryFake session;
  late SecretKeyRepositoryFake secretKeys;
  late SyncRepositoryFake sync;
  late VaultSetupUseCase useCase;
  late Uint8List password;
  late Uint8List secretKey;

  setUp(() {
    log = [];
    session = SessionRepositoryFake(log: log);
    secretKeys = SecretKeyRepositoryFake(log: log);
    sync = SyncRepositoryFake(session, log: log);
    useCase = VaultSetupUseCase(
      sessionRepository: session,
      secretKeyRepository: secretKeys,
      backupRepository: BackupRepositoryFake(session, log: log),
      syncRepository: sync,
      leftoverKeysUseCase: LeftoverKeysUseCase(
        sessionRepository: session,
        secretKeyRepository: secretKeys,
      ),
    );
    password = Uint8List.fromList([1, 2]);
    secretKey = Uint8List.fromList([7, 8]);
  });

  /// Every way to make a vault.
  final ways = <String, Future<Result<Object?>> Function()>{
    'create': () => useCase.create(password, Uint8List.fromList([1, 2])),
    'restore': () => useCase.restore('backup', password, secretKey),
    'join': () => useCase.join(_server, 'id', password, secretKey),
  };

  for (final MapEntry(key: name, value: run) in ways.entries) {
    group(name, () {
      test('clears old keys first and stores the Secret Key', () async {
        expect(await run(), isA<Ok<Object?>>());
        expect(log.take(3), ['vaultExists', 'clearLeftovers', name]);
        expect(
          secretKeys.stored,
          name == 'create'
              ? utf8.encode(SessionRepositoryFake.secretKey)
              : [7, 8],
        );
        expect(session.state, VaultState.unlocked);
        expect(password, [0, 0]);
        if (name != 'create') expect(secretKey, [0, 0]);
      });

      test('makes nothing when old keys cannot be cleared', () async {
        secretKeys.failNext['clearLeftovers'] = const AppException(
          AppError.leftoverKeysNotCleared,
        );
        expect(await run(), _appError(AppError.leftoverKeysNotCleared));
        expect(log, isNot(contains(name)));
        expect(password, [0, 0]);
      });

      test('deletes the vault if its key cannot be stored', () async {
        secretKeys.failNext['saveSecretKey'] = _storeFailed;
        expect(await run(), _appError(AppError.secureStoreFailed));
        expect(session.state, VaultState.none);
        expect(log.contains('forgetSync'), name == 'join');
      });

      test('locks the vault if it cannot be deleted either', () async {
        secretKeys.failNext['saveSecretKey'] = _storeFailed;
        session.failNext['deleteVault'] = const AppException(
          AppError.storageUnavailable,
        );
        expect(await run(), _appError(AppError.secureStoreFailed));
        expect(session.state, VaultState.locked);
      });
    });
  }

  test('create refuses two different passwords', () async {
    final confirm = Uint8List.fromList([1, 3]);
    expect(
      await useCase.create(password, confirm),
      _appError(AppError.passwordsDontMatch),
    );
    expect(log, isEmpty);
    expect(password, [0, 0]);
    expect(confirm, [0, 0]);
  });

  test('join keeps a vault whose login could not be stored', () async {
    sync
      ..unlocksOnFailure = true
      ..failNext['join'] = const AppException(AppError.syncLoginStoreFailed);
    expect(
      await useCase.join(_server, 'id', password, secretKey),
      isA<Ok<void>>(),
    );
    expect(secretKeys.stored, [7, 8]);
  });
}
