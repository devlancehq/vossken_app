import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/sync/sync_server.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/domain/use_cases/sync/sync_enable_use_case.dart';
import 'package:vossken_app/domain/use_cases/sync/sync_relogin_use_case.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/fakes/repositories/biometric_repository_fake.dart';
import '../../../../testing/fakes/repositories/session_repository_fake.dart';
import '../../../../testing/fakes/repositories/sync_repository_fake.dart';

const _server = SyncServer(origin: 'https://a.example', pin: 'pin', api: 1);
const _wrongPassword = VosskenException(VosskenError.wrongPassword, 'Test');

void main() {
  late SessionRepositoryFake session;
  late SyncRepositoryFake sync;
  late BiometricRepositoryFake biometrics;

  setUp(() {
    session = SessionRepositoryFake()..state = VaultState.unlocked;
    sync = SyncRepositoryFake(session);
    biometrics = BiometricRepositoryFake();
  });

  for (final isRight in [true, false]) {
    test('enable with a ${isRight ? 'right' : 'wrong'} password', () async {
      if (!isRight) session.failNext['verifyPassword'] = _wrongPassword;
      final password = Uint8List.fromList([1]);
      final invite = Uint8List.fromList([2]);
      final result = await SyncEnableUseCase(
        sessionRepository: session,
        syncRepository: sync,
      ).enable(_server, password, invite);
      expect(result is Ok<void>, isRight);
      expect(sync.log, isRight ? ['enableSync'] : isEmpty);
      expect(password, [0]);
      expect(invite, [0]);
    });
  }

  for (final (error, keepsKey) in [
    (null, false),
    (const AppException(AppError.syncLoginStoreFailed), false),
    (_wrongPassword, true),
  ]) {
    test('relogin ending with $error', () async {
      if (error != null) sync.failNext['relogin'] = error;
      final result = await SyncReloginUseCase(
        syncRepository: sync,
        biometricRepository: biometrics,
      ).relogin(Uint8List.fromList([1]));
      expect(result is Ok<void>, error == null);
      expect(biometrics.stored != null, keepsKey);
    });
  }
}
