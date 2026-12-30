import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/settings/auto_lock.dart';
import 'package:vossken_app/domain/models/settings/clipboard_expiry.dart';
import 'package:vossken_app/domain/models/settings/settings.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/domain/use_cases/app/app_start_use_case.dart';
import 'package:vossken_app/domain/use_cases/app/settings_apply_use_case.dart';
import 'package:vossken_app/domain/use_cases/vault/leftover_keys_use_case.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/fakes/repositories/auto_lock_repository_fake.dart';
import '../../../../testing/fakes/repositories/backup_repository_fake.dart';
import '../../../../testing/fakes/repositories/biometric_repository_fake.dart';
import '../../../../testing/fakes/repositories/clipboard_repository_fake.dart';
import '../../../../testing/fakes/repositories/credentials_repository_fake.dart';
import '../../../../testing/fakes/repositories/emergency_kit_repository_fake.dart';
import '../../../../testing/fakes/repositories/key_file_repository_fake.dart';
import '../../../../testing/fakes/repositories/screen_protection_repository_fake.dart';
import '../../../../testing/fakes/repositories/secret_key_repository_fake.dart';
import '../../../../testing/fakes/repositories/session_repository_fake.dart';
import '../../../../testing/fakes/repositories/settings_repository_fake.dart';

void main() {
  late List<String> log;
  late SessionRepositoryFake session;
  late SecretKeyRepositoryFake secretKeys;
  late SettingsRepositoryFake settings;
  late AutoLockRepositoryFake autoLock;
  late ClipboardRepositoryFake clipboard;
  late ScreenProtectionRepositoryFake screen;
  late CredentialsRepositoryFake credentials;
  late AppStartUseCase useCase;

  setUp(() {
    log = [];
    session = SessionRepositoryFake(log: log);
    secretKeys = SecretKeyRepositoryFake(log: log);
    settings = SettingsRepositoryFake(log: log);
    autoLock = AutoLockRepositoryFake();
    clipboard = ClipboardRepositoryFake();
    screen = ScreenProtectionRepositoryFake();
    credentials = CredentialsRepositoryFake();
    useCase = AppStartUseCase(
      settingsRepository: settings,
      screenProtectionRepository: screen,
      settingsApplyUseCase: SettingsApplyUseCase(
        settingsRepository: settings,
        autoLockRepository: autoLock,
        clipboardRepository: clipboard,
        screenProtectionRepository: screen,
        credentialsRepository: credentials,
      ),
      backupRepository: BackupRepositoryFake(session, log: log),
      emergencyKitRepository: EmergencyKitRepositoryFake(log: log),
      keyFileRepository: KeyFileRepositoryFake(log: log),
      biometricRepository: BiometricRepositoryFake(log: log),
      sessionRepository: session,
      leftoverKeysUseCase: LeftoverKeysUseCase(
        sessionRepository: session,
        secretKeyRepository: secretKeys,
      ),
    );
  });

  test('applies the settings and cleans up before it opens a vault', () async {
    settings.settings = const Settings(
      autoLock: AutoLock.tenMinutes,
      clipboardExpiry: ClipboardExpiry.twoMinutes,
      suggestAccounts: true,
    );
    session.state = VaultState.locked;
    final result = await useCase.start();
    expect((result as Ok<VaultState>).value, VaultState.locked);
    expect(autoLock.timeout, const Duration(minutes: 10));
    expect(clipboard.expiry, const Duration(minutes: 2));
    expect(screen.isAppWide, isTrue);
    expect(credentials.suggestAccounts, isTrue);
    expect(
      log,
      containsAll(['deleteTemporaryFiles', 'deleteKits', 'deleteKeyFiles']),
    );
    expect(log.last, 'load');
  });

  test('stops when old keys cannot be cleared', () async {
    secretKeys.failNext['clearLeftovers'] = const AppException(
      AppError.leftoverKeysNotCleared,
    );
    expect(await useCase.start(), isA<Error<VaultState>>());
    expect(log, isNot(contains('load')));
  });
}
