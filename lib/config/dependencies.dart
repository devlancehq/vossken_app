import 'package:app_links/app_links.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:vossken_biolock/vossken_biolock.dart';
import 'package:vossken_core/vossken_core.dart';
import 'package:vossken_credentials/vossken_credentials.dart';
import 'package:vossken_files/vossken_files.dart';
import 'package:vossken_keystore/vossken_keystore.dart';
import 'package:vossken_paths/vossken_paths.dart';
import 'package:vossken_scan/vossken_scan.dart';
import 'package:vossken_shield/vossken_shield.dart';

import '../data/repositories/auto_lock/auto_lock_repository.dart';
import '../data/repositories/auto_lock/auto_lock_repository_local.dart';
import '../data/repositories/backup/backup_repository.dart';
import '../data/repositories/backup/backup_repository_local.dart';
import '../data/repositories/biometric/biometric_repository.dart';
import '../data/repositories/biometric/biometric_repository_local.dart';
import '../data/repositories/clipboard/clipboard_repository.dart';
import '../data/repositories/clipboard/clipboard_repository_local.dart';
import '../data/repositories/conflict/conflict_repository.dart';
import '../data/repositories/conflict/conflict_repository_local.dart';
import '../data/repositories/credentials/credentials_repository.dart';
import '../data/repositories/credentials/credentials_repository_local.dart';
import '../data/repositories/emergency_kit/emergency_kit_repository.dart';
import '../data/repositories/emergency_kit/emergency_kit_repository_local.dart';
import '../data/repositories/folder/folder_repository.dart';
import '../data/repositories/folder/folder_repository_local.dart';
import '../data/repositories/generator/generator_repository.dart';
import '../data/repositories/generator/generator_repository_local.dart';
import '../data/repositories/import_foreign/import_foreign_repository.dart';
import '../data/repositories/import_foreign/import_foreign_repository_local.dart';
import '../data/repositories/item/item_repository.dart';
import '../data/repositories/item/item_repository_local.dart';
import '../data/repositories/key_file/key_file_repository.dart';
import '../data/repositories/key_file/key_file_repository_local.dart';
import '../data/repositories/link/link_repository.dart';
import '../data/repositories/link/link_repository_local.dart';
import '../data/repositories/scan/scan_repository.dart';
import '../data/repositories/scan/scan_repository_local.dart';
import '../data/repositories/screen_protection/screen_protection_repository.dart';
import '../data/repositories/screen_protection/screen_protection_repository_local.dart';
import '../data/repositories/secret_key/secret_key_repository.dart';
import '../data/repositories/secret_key/secret_key_repository_local.dart';
import '../data/repositories/server_link/server_link_repository.dart';
import '../data/repositories/server_link/server_link_repository_local.dart';
import '../data/repositories/session/session_repository.dart';
import '../data/repositories/session/session_repository_local.dart';
import '../data/repositories/settings/settings_repository.dart';
import '../data/repositories/settings/settings_repository_local.dart';
import '../data/repositories/sync/sync_repository.dart';
import '../data/repositories/sync/sync_repository_local.dart';
import '../data/repositories/wallet_word_list/wallet_word_list_repository.dart';
import '../data/repositories/wallet_word_list/wallet_word_list_repository_local.dart';
import '../data/services/emergency_kit_pdf_service.dart';
import '../data/services/file_service.dart';
import '../data/services/vault_path_service.dart';
import '../data/services/vault_session.dart';
import '../domain/use_cases/app/app_start_use_case.dart';
import '../domain/use_cases/app/settings_apply_use_case.dart';
import '../domain/use_cases/backup/backup_export_use_case.dart';
import '../domain/use_cases/backup/backup_import_use_case.dart';
import '../domain/use_cases/biometric/biometric_enable_use_case.dart';
import '../domain/use_cases/biometric/biometric_unlock_use_case.dart';
import '../domain/use_cases/item/item_copy_use_case.dart';
import '../domain/use_cases/scan/scan_qr_use_case.dart';
import '../domain/use_cases/sync/sync_enable_use_case.dart';
import '../domain/use_cases/sync/sync_relogin_use_case.dart';
import '../domain/use_cases/vault/leftover_keys_use_case.dart';
import '../domain/use_cases/vault/password_change_use_case.dart';
import '../domain/use_cases/vault/secret_key_read_use_case.dart';
import '../domain/use_cases/vault/vault_delete_use_case.dart';
import '../domain/use_cases/vault/vault_setup_use_case.dart';
import '../domain/use_cases/vault/vault_unlock_use_case.dart';

/// The real data layer on top of [core].
List<SingleChildWidget> providersLocal({required VosskenCore core}) => [
  Provider(create: (_) => AppLinks()),
  Provider(create: (_) => VosskenBiolock()),
  Provider(create: (_) => VosskenCredentials()),
  Provider(create: (_) => VosskenFiles()),
  Provider(create: (_) => VosskenKeystore()),
  Provider(create: (_) => VosskenPaths()),
  Provider(create: (_) => VosskenScan()),
  Provider(create: (_) => VosskenShield()),
  Provider(create: (_) => const FileService()),
  Provider(create: (context) => VaultPathService(paths: context.read())),
  Provider(create: (_) => EmergencyKitPdfService()),
  ChangeNotifierProvider(create: (_) => VaultSession(core: core)),
  ChangeNotifierProvider<SessionRepository>(
    create: (context) => SessionRepositoryLocal(
      session: context.read(),
      vaultPathService: context.read(),
      fileService: context.read(),
    ),
  ),
  Provider<ItemRepository>(
    create: (context) => ItemRepositoryLocal(
      session: context.read(),
    ),
  ),
  Provider<ConflictRepository>(
    create: (context) => ConflictRepositoryLocal(
      session: context.read(),
    ),
  ),
  Provider<FolderRepository>(
    create: (context) => FolderRepositoryLocal(
      session: context.read(),
    ),
  ),
  Provider<GeneratorRepository>(
    create: (context) => GeneratorRepositoryLocal(
      session: context.read(),
    ),
  ),
  Provider<BackupRepository>(
    create: (context) => BackupRepositoryLocal(
      session: context.read(),
      files: context.read(),
      fileService: context.read(),
      vaultPathService: context.read(),
    ),
    dispose: (_, repository) => repository.dispose(),
  ),
  ChangeNotifierProvider<ImportForeignRepository>(
    create: (context) => ImportForeignRepositoryLocal(
      session: context.read(),
      files: context.read(),
      credentials: context.read(),
    ),
  ),
  ChangeNotifierProvider<SyncRepository>(
    create: (context) => SyncRepositoryLocal(
      session: context.read(),
      keystore: context.read(),
      vaultPathService: context.read(),
    ),
  ),
  ChangeNotifierProvider<ServerLinkRepository>(
    create: (context) => ServerLinkRepositoryLocal(
      links: context.read<AppLinks>().uriLinkStream,
    ),
  ),
  ChangeNotifierProvider<SettingsRepository>(
    create: (context) => SettingsRepositoryLocal(
      fileService: context.read(),
      vaultPathService: context.read(),
    ),
  ),
  Provider<SecretKeyRepository>(
    create: (context) => SecretKeyRepositoryLocal(
      keystore: context.read(),
    ),
  ),
  ChangeNotifierProvider<BiometricRepository>(
    create: (context) => BiometricRepositoryLocal(
      biolock: context.read(),
      fileService: context.read(),
      vaultPathService: context.read(),
    ),
  ),
  ChangeNotifierProvider<ClipboardRepository>(
    create: (context) => ClipboardRepositoryLocal(
      shield: context.read(),
    ),
  ),
  ChangeNotifierProvider<ScreenProtectionRepository>(
    create: (context) => ScreenProtectionRepositoryLocal(
      shield: context.read(),
    ),
  ),
  Provider<AutoLockRepository>(
    create: (context) => AutoLockRepositoryLocal(
      lock: context.read<VaultSession>().lock,
      systemLocks: context.read<VosskenShield>().systemLocks,
    ),
    dispose: (_, repository) => repository.dispose(),
  ),
  Provider<ScanRepository>(
    create: (context) {
      final session = context.read<VaultSession>();
      return ScanRepositoryLocal(
        scanner: context.read(),
        vaultState: session,
        isUnlocked: () => session.isUnlocked,
      );
    },
    dispose: (_, repository) => repository.dispose(),
  ),
  ChangeNotifierProvider<CredentialsRepository>(
    create: (context) => CredentialsRepositoryLocal(
      session: context.read(),
      credentials: context.read(),
      fileService: context.read(),
      vaultPathService: context.read(),
    ),
  ),
  Provider<LinkRepository>(create: (_) => LinkRepositoryLocal()),
  Provider<EmergencyKitRepository>(
    create: (context) => EmergencyKitRepositoryLocal(
      pdfService: context.read(),
      fileService: context.read(),
      vaultPathService: context.read(),
      files: context.read(),
    ),
  ),
  Provider<KeyFileRepository>(
    create: (context) => KeyFileRepositoryLocal(
      files: context.read(),
      fileService: context.read(),
      vaultPathService: context.read(),
    ),
  ),
  Provider<WalletWordListRepository>(
    create: (_) => WalletWordListRepositoryLocal(),
  ),
  Provider(
    create: (context) => LeftoverKeysUseCase(
      sessionRepository: context.read(),
      secretKeyRepository: context.read(),
    ),
  ),
  Provider(
    create: (context) => SettingsApplyUseCase(
      settingsRepository: context.read(),
      autoLockRepository: context.read(),
      clipboardRepository: context.read(),
      screenProtectionRepository: context.read(),
      credentialsRepository: context.read(),
    ),
  ),
  Provider(
    create: (context) => AppStartUseCase(
      settingsRepository: context.read(),
      screenProtectionRepository: context.read(),
      settingsApplyUseCase: context.read(),
      backupRepository: context.read(),
      emergencyKitRepository: context.read(),
      keyFileRepository: context.read(),
      biometricRepository: context.read(),
      sessionRepository: context.read(),
      leftoverKeysUseCase: context.read(),
    ),
  ),
  Provider(
    create: (context) => BackupExportUseCase(
      sessionRepository: context.read(),
      backupRepository: context.read(),
      autoLockRepository: context.read(),
      settingsRepository: context.read(),
    ),
  ),
  Provider(
    create: (context) => BackupImportUseCase(
      backupRepository: context.read(),
      secretKeyRepository: context.read(),
    ),
  ),
  Provider(
    create: (context) => BiometricEnableUseCase(
      sessionRepository: context.read(),
      biometricRepository: context.read(),
    ),
  ),
  Provider(
    create: (context) => BiometricUnlockUseCase(
      sessionRepository: context.read(),
      secretKeyRepository: context.read(),
      biometricRepository: context.read(),
    ),
  ),
  Provider(
    create: (context) => ItemCopyUseCase(
      itemRepository: context.read(),
      clipboardRepository: context.read(),
    ),
  ),
  Provider(
    create: (context) => ScanQrUseCase(
      scanRepository: context.read(),
      autoLockRepository: context.read(),
      serverLinkRepository: context.read(),
    ),
  ),
  Provider(
    create: (context) => SyncEnableUseCase(
      sessionRepository: context.read(),
      syncRepository: context.read(),
    ),
  ),
  Provider(
    create: (context) => SyncReloginUseCase(
      syncRepository: context.read(),
      biometricRepository: context.read(),
    ),
  ),
  Provider(
    create: (context) => PasswordChangeUseCase(
      sessionRepository: context.read(),
      biometricRepository: context.read(),
    ),
  ),
  Provider(
    create: (context) => SecretKeyReadUseCase(
      sessionRepository: context.read(),
      secretKeyRepository: context.read(),
    ),
  ),
  Provider(
    create: (context) => VaultDeleteUseCase(
      sessionRepository: context.read(),
      secretKeyRepository: context.read(),
      biometricRepository: context.read(),
      syncRepository: context.read(),
      credentialsRepository: context.read(),
      settingsRepository: context.read(),
      clipboardRepository: context.read(),
      settingsApplyUseCase: context.read(),
    ),
  ),
  Provider(
    create: (context) => VaultSetupUseCase(
      sessionRepository: context.read(),
      secretKeyRepository: context.read(),
      backupRepository: context.read(),
      syncRepository: context.read(),
      leftoverKeysUseCase: context.read(),
    ),
  ),
  Provider(
    create: (context) => VaultUnlockUseCase(
      sessionRepository: context.read(),
      secretKeyRepository: context.read(),
      biometricRepository: context.read(),
      syncRepository: context.read(),
    ),
  ),
];
