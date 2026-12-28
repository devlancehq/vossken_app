import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:vossken_app/config/dependencies.dart';
import 'package:vossken_app/data/repositories/auto_lock/auto_lock_repository.dart';
import 'package:vossken_app/data/repositories/backup/backup_repository.dart';
import 'package:vossken_app/data/repositories/biometric/biometric_repository.dart';
import 'package:vossken_app/data/repositories/clipboard/clipboard_repository.dart';
import 'package:vossken_app/data/repositories/credentials/credentials_repository.dart';
import 'package:vossken_app/data/repositories/emergency_kit/emergency_kit_repository.dart';
import 'package:vossken_app/data/repositories/folder/folder_repository.dart';
import 'package:vossken_app/data/repositories/generator/generator_repository.dart';
import 'package:vossken_app/data/repositories/import_foreign/import_foreign_repository.dart';
import 'package:vossken_app/data/repositories/item/item_repository.dart';
import 'package:vossken_app/data/repositories/key_file/key_file_repository.dart';
import 'package:vossken_app/data/repositories/link/link_repository.dart';
import 'package:vossken_app/data/repositories/scan/scan_repository.dart';
import 'package:vossken_app/data/repositories/screen_protection/screen_protection_repository.dart';
import 'package:vossken_app/data/repositories/secret_key/secret_key_repository.dart';
import 'package:vossken_app/data/repositories/server_link/server_link_repository.dart';
import 'package:vossken_app/data/repositories/session/session_repository.dart';
import 'package:vossken_app/data/repositories/settings/settings_repository.dart';
import 'package:vossken_app/data/repositories/sync/sync_repository.dart';
import 'package:vossken_app/domain/use_cases/app/app_start_use_case.dart';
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

import '../../testing/fakes/vossken_core_fake.dart';

void main() {
  testWidgets('every repository and use case can be created', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      MultiProvider(
        providers: providersLocal(core: VosskenCoreFake()),
        child: Builder(
          builder: (builderContext) {
            context = builderContext;
            return const SizedBox();
          },
        ),
      ),
    );

    final created = <Object>[
      context.read<AutoLockRepository>(),
      context.read<BackupRepository>(),
      context.read<BiometricRepository>(),
      context.read<ClipboardRepository>(),
      context.read<CredentialsRepository>(),
      context.read<EmergencyKitRepository>(),
      context.read<FolderRepository>(),
      context.read<GeneratorRepository>(),
      context.read<ImportForeignRepository>(),
      context.read<ItemRepository>(),
      context.read<KeyFileRepository>(),
      context.read<LinkRepository>(),
      context.read<ScanRepository>(),
      context.read<ScreenProtectionRepository>(),
      context.read<SecretKeyRepository>(),
      context.read<ServerLinkRepository>(),
      context.read<SessionRepository>(),
      context.read<SettingsRepository>(),
      context.read<SyncRepository>(),
      context.read<AppStartUseCase>(),
      context.read<BackupExportUseCase>(),
      context.read<BackupImportUseCase>(),
      context.read<BiometricEnableUseCase>(),
      context.read<BiometricUnlockUseCase>(),
      context.read<ItemCopyUseCase>(),
      context.read<ScanQrUseCase>(),
      context.read<SyncEnableUseCase>(),
      context.read<SyncReloginUseCase>(),
      context.read<LeftoverKeysUseCase>(),
      context.read<PasswordChangeUseCase>(),
      context.read<SecretKeyReadUseCase>(),
      context.read<VaultDeleteUseCase>(),
      context.read<VaultSetupUseCase>(),
      context.read<VaultUnlockUseCase>(),
    ];
    expect(created, hasLength(34));

    await tester.pumpWidget(const SizedBox());
  });
}
