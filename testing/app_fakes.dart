import 'dart:convert';

import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:vossken_app/data/repositories/auto_lock/auto_lock_repository.dart';
import 'package:vossken_app/data/repositories/backup/backup_repository.dart';
import 'package:vossken_app/data/repositories/biometric/biometric_repository.dart';
import 'package:vossken_app/data/repositories/clipboard/clipboard_repository.dart';
import 'package:vossken_app/data/repositories/conflict/conflict_repository.dart';
import 'package:vossken_app/data/repositories/credentials/credentials_repository.dart';
import 'package:vossken_app/data/repositories/emergency_kit/emergency_kit_repository.dart';
import 'package:vossken_app/data/repositories/folder/folder_repository.dart';
import 'package:vossken_app/data/repositories/generator/generator_repository.dart';
import 'package:vossken_app/data/repositories/import_foreign/import_foreign_repository.dart';
import 'package:vossken_app/data/repositories/item/item_repository.dart';
import 'package:vossken_app/data/repositories/key_file/key_file_repository.dart';
import 'package:vossken_app/data/repositories/link/link_repository.dart';
import 'package:vossken_app/data/repositories/screen_protection/screen_protection_repository.dart';
import 'package:vossken_app/data/repositories/server_link/server_link_repository.dart';
import 'package:vossken_app/data/repositories/server_link/server_link_repository_local.dart';
import 'package:vossken_app/data/repositories/session/session_repository.dart';
import 'package:vossken_app/data/repositories/settings/settings_repository.dart';
import 'package:vossken_app/data/repositories/sync/sync_repository.dart';
import 'package:vossken_app/data/repositories/wallet_word_list/wallet_word_list_repository.dart';
import 'package:vossken_app/domain/models/biometric/biometric_gate.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/domain/use_cases/app/app_start_use_case.dart';
import 'package:vossken_app/domain/use_cases/app/settings_apply_use_case.dart';
import 'package:vossken_app/domain/use_cases/backup/backup_export_use_case.dart';
import 'package:vossken_app/domain/use_cases/backup/backup_import_use_case.dart';
import 'package:vossken_app/domain/use_cases/biometric/biometric_enable_use_case.dart';
import 'package:vossken_app/domain/use_cases/biometric/biometric_unlock_use_case.dart';
import 'package:vossken_app/domain/use_cases/item/item_copy_use_case.dart';
import 'package:vossken_app/domain/use_cases/scan/scan_qr_use_case.dart';
import 'package:vossken_app/domain/use_cases/sync/sync_enable_use_case.dart';
import 'package:vossken_app/domain/use_cases/sync/sync_relogin_use_case.dart';
import 'package:vossken_app/domain/use_cases/vault/leftover_keys_use_case.dart';
import 'package:vossken_app/domain/use_cases/vault/password_change_use_case.dart';
import 'package:vossken_app/domain/use_cases/vault/secret_key_read_use_case.dart';
import 'package:vossken_app/domain/use_cases/vault/vault_delete_use_case.dart';
import 'package:vossken_app/domain/use_cases/vault/vault_setup_use_case.dart';
import 'package:vossken_app/domain/use_cases/vault/vault_unlock_use_case.dart';
import 'package:vossken_app/ui/all_items/view_models/all_items_viewmodel.dart';
import 'package:vossken_app/ui/auto_lock/view_models/auto_lock_viewmodel.dart';
import 'package:vossken_app/ui/generator/view_models/generator_viewmodel.dart';
import 'package:vossken_app/ui/item_details/view_models/item_details_viewmodel.dart';
import 'package:vossken_app/ui/item_edit/view_models/item_edit_viewmodel.dart';
import 'package:vossken_app/ui/onboarding/view_models/create_vault_viewmodel.dart';
import 'package:vossken_app/ui/onboarding/view_models/emergency_kit_viewmodel.dart';
import 'package:vossken_app/ui/search/view_models/search_viewmodel.dart';
import 'package:vossken_app/ui/settings/view_models/secret_key_viewmodel.dart';
import 'package:vossken_app/ui/settings/view_models/settings_viewmodel.dart';
import 'package:vossken_app/ui/start/view_models/start_viewmodel.dart';
import 'package:vossken_app/ui/unlock/view_models/unlock_viewmodel.dart';
import 'package:vossken_app/ui/vault/view_models/vault_viewmodel.dart';

import 'fakes/repositories/auto_lock_repository_fake.dart';
import 'fakes/repositories/backup_repository_fake.dart';
import 'fakes/repositories/biometric_repository_fake.dart';
import 'fakes/repositories/clipboard_repository_fake.dart';
import 'fakes/repositories/conflict_repository_fake.dart';
import 'fakes/repositories/credentials_repository_fake.dart';
import 'fakes/repositories/emergency_kit_repository_fake.dart';
import 'fakes/repositories/folder_repository_fake.dart';
import 'fakes/repositories/generator_repository_fake.dart';
import 'fakes/repositories/import_foreign_repository_fake.dart';
import 'fakes/repositories/item_repository_fake.dart';
import 'fakes/repositories/key_file_repository_fake.dart';
import 'fakes/repositories/link_repository_fake.dart';
import 'fakes/repositories/scan_repository_fake.dart';
import 'fakes/repositories/screen_protection_repository_fake.dart';
import 'fakes/repositories/secret_key_repository_fake.dart';
import 'fakes/repositories/session_repository_fake.dart';
import 'fakes/repositories/settings_repository_fake.dart';
import 'fakes/repositories/sync_repository_fake.dart';
import 'fakes/repositories/wallet_word_list_repository_fake.dart';

/// The app's view models with real use cases on fake repositories.
class AppFakes {
  final List<String> log = [];
  late final session = SessionRepositoryFake(log: log)..damaged = const [];
  late final items = ItemRepositoryFake(log: log, folders: folders);
  late final folders = FolderRepositoryFake(log: log);
  late final conflicts = ConflictRepositoryFake(log: log);
  final generator = GeneratorRepositoryFake();
  late final settings = SettingsRepositoryFake(log: log);
  late final secretKeys = SecretKeyRepositoryFake(log: log);
  late final kits = EmergencyKitRepositoryFake(log: log);
  late final clipboard = ClipboardRepositoryFake(log: log);
  late final keyFiles = KeyFileRepositoryFake(log: log);
  late final biometrics = BiometricRepositoryFake(log: log)
    ..gateValue = const BiometricGate.off()
    ..stored = null;
  late final sync = SyncRepositoryFake(session, log: log);
  late final backups = BackupRepositoryFake(session, log: log);
  late final exports = ImportForeignRepositoryFake(log: log);
  late final credentials = CredentialsRepositoryFake(log: log);
  final links = LinkRepositoryFake();
  final screen = ScreenProtectionRepositoryFake();
  final autoLock = AutoLockRepositoryFake();

  late final _leftoverKeys = LeftoverKeysUseCase(
    sessionRepository: session,
    secretKeyRepository: secretKeys,
  );
  late final _settingsApply = SettingsApplyUseCase(
    settingsRepository: settings,
    autoLockRepository: autoLock,
    clipboardRepository: clipboard,
    screenProtectionRepository: screen,
    credentialsRepository: credentials,
  );
  late final vaultDelete = VaultDeleteUseCase(
    sessionRepository: session,
    secretKeyRepository: secretKeys,
    biometricRepository: biometrics,
    syncRepository: sync,
    credentialsRepository: credentials,
    settingsRepository: settings,
    clipboardRepository: clipboard,
    settingsApplyUseCase: _settingsApply,
  );
  late final _appStart = AppStartUseCase(
    settingsRepository: settings,
    screenProtectionRepository: screen,
    settingsApplyUseCase: _settingsApply,
    backupRepository: backups,
    emergencyKitRepository: kits,
    keyFileRepository: keyFiles,
    biometricRepository: biometrics,
    sessionRepository: session,
    leftoverKeysUseCase: _leftoverKeys,
  );
  late final vaultSetup = VaultSetupUseCase(
    sessionRepository: session,
    secretKeyRepository: secretKeys,
    backupRepository: backups,
    syncRepository: sync,
    leftoverKeysUseCase: _leftoverKeys,
  );
  late final _secretKeyRead = SecretKeyReadUseCase(
    sessionRepository: session,
    secretKeyRepository: secretKeys,
  );

  late final _vaultUnlock = VaultUnlockUseCase(
    sessionRepository: session,
    secretKeyRepository: secretKeys,
    biometricRepository: biometrics,
    syncRepository: sync,
  );

  late final _biometricUnlock = BiometricUnlockUseCase(
    sessionRepository: session,
    secretKeyRepository: secretKeys,
    biometricRepository: biometrics,
  );
  late final biometricEnable = BiometricEnableUseCase(
    sessionRepository: session,
    biometricRepository: biometrics,
  );

  late final passwordChange = PasswordChangeUseCase(
    sessionRepository: session,
    biometricRepository: biometrics,
  );

  late final backupExport = BackupExportUseCase(
    sessionRepository: session,
    backupRepository: backups,
    autoLockRepository: autoLock,
    settingsRepository: settings,
  );

  late final backupImport = BackupImportUseCase(
    backupRepository: backups,
    secretKeyRepository: secretKeys,
  );

  final serverLinks = ServerLinkRepositoryLocal();
  late final syncEnable = SyncEnableUseCase(
    sessionRepository: session,
    syncRepository: sync,
  );

  late final syncRelogin = SyncReloginUseCase(
    syncRepository: sync,
    biometricRepository: biometrics,
  );

  final scanner = ScanRepositoryFake();
  late final scanQr = ScanQrUseCase(
    scanRepository: scanner,
    autoLockRepository: autoLock,
    serverLinkRepository: serverLinks,
  );

  late final _itemCopy = ItemCopyUseCase(
    itemRepository: items,
    clipboardRepository: clipboard,
  );

  /// As when the app opens and there is a vault with [password].
  void lockedVault({String password = 'right'}) {
    session
      ..state = VaultState.locked
      ..password = utf8.encode(password);
    secretKeys.stored = SessionRepositoryFake.secretKey.codeUnits;
  }

  /// As right after a vault was created.
  void unlock() {
    session.state = VaultState.unlocked;
    secretKeys.stored = SessionRepositoryFake.secretKey.codeUnits;
  }

  StartViewModel start() => StartViewModel(appStartUseCase: _appStart);

  AutoLockViewModel autoLockViewModel() => AutoLockViewModel(
    sessionRepository: session,
    autoLockRepository: autoLock,
  );

  UnlockViewModel unlockVault() => UnlockViewModel(
    vaultUnlockUseCase: _vaultUnlock,
    biometricUnlockUseCase: _biometricUnlock,
    biometricRepository: biometrics,
    syncRepository: sync,
  );

  VaultViewModel vault() => VaultViewModel(
    itemRepository: items,
    conflictRepository: conflicts,
    folderRepository: folders,
    sessionRepository: session,
    syncRepository: sync,
  );

  AllItemsViewModel allItems() => AllItemsViewModel(
    itemRepository: items,
    folderRepository: folders,
    settingsRepository: settings,
  );

  SearchViewModel search({String? folderId}) => SearchViewModel(
    folderId: folderId,
    itemRepository: items,
    folderRepository: folders,
    autoLockRepository: autoLock,
  );

  ItemEditViewModel newItem({String? folderId}) => ItemEditViewModel(
    itemRepository: items,
    folderRepository: folders,
    autoLockRepository: autoLock,
    screenProtectionRepository: screen,
    credentialsRepository: credentials,
    folderId: folderId,
  );

  ItemEditViewModel editItem(String itemId) => ItemEditViewModel(
    itemRepository: items,
    folderRepository: folders,
    autoLockRepository: autoLock,
    screenProtectionRepository: screen,
    credentialsRepository: credentials,
    itemId: itemId,
  );

  ItemDetailsViewModel itemDetails(String itemId) => ItemDetailsViewModel(
    itemId: itemId,
    itemRepository: items,
    folderRepository: folders,
    itemCopyUseCase: _itemCopy,
    keyFileRepository: keyFiles,
    linkRepository: links,
    screenProtectionRepository: screen,
    sessionRepository: session,
    autoLockRepository: autoLock,
    credentialsRepository: credentials,
  );

  GeneratorViewModel passwordGenerator() => GeneratorViewModel(
    generatorRepository: generator,
    settingsRepository: settings,
    clipboardRepository: clipboard,
    screenProtectionRepository: screen,
  );

  SettingsViewModel settingsViewModel() => SettingsViewModel(
    settingsRepository: settings,
    autoLockRepository: autoLock,
    clipboardRepository: clipboard,
    screenProtectionRepository: screen,
    sessionRepository: session,
    biometricRepository: biometrics,
    syncRepository: sync,
    credentialsRepository: credentials,
    linkRepository: links,
  );

  CreateVaultViewModel createVault() => CreateVaultViewModel(
    vaultSetupUseCase: vaultSetup,
    linkRepository: links,
  );

  EmergencyKitViewModel emergencyKit() => EmergencyKitViewModel(
    secretKeyReadUseCase: _secretKeyRead,
    sessionRepository: session,
    screenProtectionRepository: screen,
    clipboardRepository: clipboard,
    emergencyKitRepository: kits,
    autoLockRepository: autoLock,
  );

  SecretKeyViewModel secretKeyViewModel() => SecretKeyViewModel(
    secretKeyReadUseCase: _secretKeyRead,
    sessionRepository: session,
    screenProtectionRepository: screen,
    clipboardRepository: clipboard,
    emergencyKitRepository: kits,
    autoLockRepository: autoLock,
    settingsRepository: settings,
  );

  /// What the routes read.
  List<SingleChildWidget> get providers => [
    ListenableProvider<SessionRepository>.value(value: session),
    ListenableProvider<ScreenProtectionRepository>.value(value: screen),
    ListenableProvider<ClipboardRepository>.value(value: clipboard),
    ListenableProvider<SettingsRepository>.value(value: settings),
    ListenableProvider<BiometricRepository>.value(value: biometrics),
    ListenableProvider<SyncRepository>.value(value: sync),
    ListenableProvider<CredentialsRepository>.value(value: credentials),
    ListenableProvider<ServerLinkRepository>.value(value: serverLinks),
    Provider<ItemRepository>.value(value: items),
    Provider<FolderRepository>.value(value: folders),
    Provider<ConflictRepository>.value(value: conflicts),
    Provider<GeneratorRepository>.value(value: generator),
    Provider<KeyFileRepository>.value(value: keyFiles),
    Provider<LinkRepository>.value(value: links),
    Provider<WalletWordListRepository>.value(
      value: WalletWordListRepositoryFake(),
    ),
    Provider<EmergencyKitRepository>.value(value: kits),
    Provider<AutoLockRepository>.value(value: autoLock),
    Provider.value(value: _appStart),
    Provider.value(value: vaultSetup),
    Provider.value(value: _secretKeyRead),
    Provider.value(value: _vaultUnlock),
    Provider.value(value: _biometricUnlock),
    Provider.value(value: biometricEnable),
    Provider<BackupRepository>.value(value: backups),
    ListenableProvider<ImportForeignRepository>.value(value: exports),
    Provider.value(value: backupExport),
    Provider.value(value: backupImport),
    Provider.value(value: passwordChange),
    Provider.value(value: vaultDelete),
    Provider.value(value: _itemCopy),
    Provider.value(value: scanQr),
    Provider.value(value: syncEnable),
    Provider.value(value: syncRelogin),
  ];
}
