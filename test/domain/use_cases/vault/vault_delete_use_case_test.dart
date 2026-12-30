import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/settings/auto_lock.dart';
import 'package:vossken_app/domain/models/settings/clipboard_expiry.dart';
import 'package:vossken_app/domain/models/settings/settings.dart';
import 'package:vossken_app/domain/models/sync/sync_phase.dart';
import 'package:vossken_app/domain/models/sync/sync_status.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/domain/use_cases/app/settings_apply_use_case.dart';
import 'package:vossken_app/domain/use_cases/vault/vault_delete_use_case.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/fakes/repositories/auto_lock_repository_fake.dart';
import '../../../../testing/fakes/repositories/biometric_repository_fake.dart';
import '../../../../testing/fakes/repositories/clipboard_repository_fake.dart';
import '../../../../testing/fakes/repositories/credentials_repository_fake.dart';
import '../../../../testing/fakes/repositories/screen_protection_repository_fake.dart';
import '../../../../testing/fakes/repositories/secret_key_repository_fake.dart';
import '../../../../testing/fakes/repositories/session_repository_fake.dart';
import '../../../../testing/fakes/repositories/settings_repository_fake.dart';
import '../../../../testing/fakes/repositories/sync_repository_fake.dart';

const _all = [
  'deleteVault',
  'deleteSecretKey',
  'disableBiometrics',
  'forgetSync',
  'forgetPasskeys',
  'resetSettings',
  'clearClipboard',
];

Matcher _failedWith(AppError error) => isA<Error<void>>().having(
  (result) => result.error,
  'error',
  isA<AppException>().having((e) => e.error, 'error', error),
);

void main() {
  late List<String> log;
  late SessionRepositoryFake session;
  late SecretKeyRepositoryFake secretKeys;
  late SettingsRepositoryFake settings;
  late AutoLockRepositoryFake autoLock;
  late ClipboardRepositoryFake clipboard;
  late ScreenProtectionRepositoryFake screen;
  late SyncRepositoryFake sync;
  late VaultDeleteUseCase useCase;

  setUp(() {
    log = [];
    session = SessionRepositoryFake(log: log)..state = VaultState.unlocked;
    secretKeys = SecretKeyRepositoryFake(log: log)..stored = [7];
    settings = SettingsRepositoryFake(log: log);
    autoLock = AutoLockRepositoryFake();
    clipboard = ClipboardRepositoryFake(log: log);
    screen = ScreenProtectionRepositoryFake();
    sync = SyncRepositoryFake(session, log: log);
    useCase = VaultDeleteUseCase(
      sessionRepository: session,
      secretKeyRepository: secretKeys,
      biometricRepository: BiometricRepositoryFake(log: log),
      syncRepository: sync,
      credentialsRepository: CredentialsRepositoryFake(log: log),
      settingsRepository: settings,
      clipboardRepository: clipboard,
      settingsApplyUseCase: SettingsApplyUseCase(
        settingsRepository: settings,
        autoLockRepository: autoLock,
        clipboardRepository: clipboard,
        screenProtectionRepository: screen,
        credentialsRepository: CredentialsRepositoryFake(log: log),
      ),
    );
  });

  Uint8List password(int last) => Uint8List.fromList([1, last]);

  test('deletes the vault first and then everything around it', () async {
    expect(
      await useCase.delete(password(1), isConfirmed: true),
      isA<Ok<void>>(),
    );
    expect(log, _all);
  });

  test('signs this device out of sync first', () async {
    sync.show(SyncPhase.idle, status: const SyncStatus(on: true));
    await useCase.delete(password(9), isConfirmed: true);
    expect(log, isNot(contains('signOutThisDevice')));
    log.clear();
    sync.failNext['signOutThisDevice'] = const AppException(
      AppError.fileFailed,
    );
    expect(
      await useCase.delete(password(1), isConfirmed: true),
      isA<Ok<void>>(),
    );
    expect(log, ['signOutThisDevice', ..._all]);
  });

  test('has nothing to sign out after a sign-out', () async {
    sync.show(
      SyncPhase.idle,
      status: const SyncStatus(on: true, signedOut: true),
    );
    await useCase.delete(password(1), isConfirmed: true);
    expect(log, _all);
  });

  test('deletes nothing without the confirmation', () async {
    final typed = password(1);
    expect(
      await useCase.delete(typed, isConfirmed: false),
      isA<Error<void>>(),
    );
    expect(log, isEmpty);
    expect(typed, [0, 0]);
  });

  test('deletes nothing with a wrong password', () async {
    expect(
      await useCase.delete(password(9), isConfirmed: true),
      isA<Error<void>>(),
    );
    expect(log, ['deleteVault']);
    expect(secretKeys.stored, [7]);
  });

  test('goes on after a failure and reports it', () async {
    secretKeys.failNext['deleteSecretKey'] = const AppException(
      AppError.secureStoreFailed,
    );
    expect(
      await useCase.delete(password(1), isConfirmed: true),
      _failedWith(AppError.vaultLeftovers),
    );
    expect(log, _all);
  });

  test('puts the default settings into effect', () async {
    settings.settings = const Settings(
      autoLock: AutoLock.never,
      clipboardExpiry: ClipboardExpiry.never,
      blockScreenshots: false,
    );
    await useCase.delete(password(1), isConfirmed: true);
    const defaults = Settings();
    expect(autoLock.timeout, defaults.autoLock.timeout);
    expect(clipboard.expiry, defaults.clipboardExpiry.duration);
    expect(screen.isAppWide, defaults.blockScreenshots);
  });

  test('keeps everything else when the vault can’t be deleted', () async {
    session.failNext['deleteVault'] = const AppException(AppError.fileFailed);
    expect(
      await useCase.delete(password(1), isConfirmed: true),
      _failedWith(AppError.vaultNotDeleted),
    );
    expect(session.state, VaultState.locked);
    expect(log, ['deleteVault']);
    expect(secretKeys.stored, [7]);
  });
}
