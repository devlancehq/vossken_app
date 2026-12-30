import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPage;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show MaterialPage;
import 'package:provider/provider.dart';

import '../data/repositories/session/session_repository.dart';
import '../domain/models/backup/export_result.dart';
import '../domain/models/backup/import_result.dart';
import '../domain/models/conflict/conflict_choice.dart';
import '../domain/models/vault/vault_state.dart';
import '../ui/all_items/view_models/all_items_viewmodel.dart';
import '../ui/all_items/widgets/all_items_screen.dart';
import '../ui/folder/view_models/folder_viewmodel.dart';
import '../ui/folder/widgets/folder_screen.dart';
import '../ui/generator/widgets/generator_provider.dart';
import '../ui/generator/widgets/generator_screen.dart';
import '../ui/import_foreign/view_models/import_foreign_viewmodel.dart';
import '../ui/import_foreign/widgets/import_foreign_screen.dart';
import '../ui/item_details/view_models/item_details_viewmodel.dart';
import '../ui/item_details/widgets/item_details_screen.dart';
import '../ui/item_edit/view_models/item_edit_viewmodel.dart';
import '../ui/item_edit/widgets/item_edit_screen.dart';
import '../ui/onboarding/view_models/create_vault_viewmodel.dart';
import '../ui/onboarding/view_models/emergency_kit_viewmodel.dart';
import '../ui/onboarding/view_models/restore_vault_viewmodel.dart';
import '../ui/onboarding/widgets/create_vault_screen.dart';
import '../ui/onboarding/widgets/emergency_kit_screen.dart';
import '../ui/onboarding/widgets/restore_vault_screen.dart';
import '../ui/onboarding/widgets/vault_joined_screen.dart';
import '../ui/onboarding/widgets/vault_restored_screen.dart';
import '../ui/onboarding/widgets/welcome_screen.dart';
import '../ui/search/view_models/search_viewmodel.dart';
import '../ui/search/widgets/search_screen.dart';
import '../ui/selection/view_models/move_viewmodel.dart';
import '../ui/selection/widgets/move_screen.dart';
import '../ui/settings/view_models/backup_export_viewmodel.dart';
import '../ui/settings/view_models/backup_import_viewmodel.dart';
import '../ui/settings/view_models/licenses_viewmodel.dart';
import '../ui/settings/view_models/passkeys_viewmodel.dart';
import '../ui/settings/view_models/password_change_viewmodel.dart';
import '../ui/settings/view_models/secret_key_viewmodel.dart';
import '../ui/settings/view_models/settings_viewmodel.dart';
import '../ui/settings/widgets/backup_export_screen.dart';
import '../ui/settings/widgets/backup_import_screen.dart';
import '../ui/settings/widgets/ios/choice_screens_ios.dart';
import '../ui/settings/widgets/ios/licenses_screen_ios.dart';
import '../ui/settings/widgets/passkeys_screen.dart';
import '../ui/settings/widgets/password_change_screen.dart';
import '../ui/settings/widgets/secret_key_screen.dart';
import '../ui/settings/widgets/settings_screen.dart';
import '../ui/shell/widgets/app_shell.dart';
import '../ui/shell/widgets/tab_stack.dart';
import '../ui/start/view_models/start_viewmodel.dart';
import '../ui/start/widgets/start_screen.dart';
import '../ui/sync/view_models/conflict_viewmodel.dart';
import '../ui/sync/view_models/conflicts_viewmodel.dart';
import '../ui/sync/view_models/devices_viewmodel.dart';
import '../ui/sync/view_models/join_vault_viewmodel.dart';
import '../ui/sync/view_models/server_pin_viewmodel.dart';
import '../ui/sync/view_models/sync_enable_viewmodel.dart';
import '../ui/sync/view_models/sync_viewmodel.dart';
import '../ui/sync/widgets/conflict_screen.dart';
import '../ui/sync/widgets/conflicts_screen.dart';
import '../ui/sync/widgets/devices_screen.dart';
import '../ui/sync/widgets/join_vault_screen.dart';
import '../ui/sync/widgets/server_pin_screen.dart';
import '../ui/sync/widgets/sync_screen.dart';
import '../ui/sync/widgets/sync_setup_screen.dart';
import '../ui/unlock/view_models/unlock_viewmodel.dart';
import '../ui/unlock/widgets/unlock_screen.dart';
import '../ui/vault/view_models/vault_viewmodel.dart';
import '../ui/vault/widgets/vault_screen.dart';
import 'routes.dart';

/// Each route keeps its view model while it is open and disposes it after.
///
/// The state of [session] decides which routes can be open, so locking the
/// vault always leads to the unlock screen.
GoRouter router(SessionRepository session) => GoRouter(
  initialLocation: Routes.start,
  refreshListenable: session,
  redirect: (context, state) => redirectFor(
    session.state,
    state.matchedLocation,
  ),
  routes: [
    GoRoute(
      path: Routes.start,
      builder: (context, state) => ChangeNotifierProvider(
        create: (context) => StartViewModel(appStartUseCase: context.read()),
        builder: (context, _) => StartScreen(viewModel: context.read()),
      ),
    ),
    GoRoute(
      path: Routes.welcome,
      builder: (context, state) => const WelcomeScreen(),
      routes: [
        GoRoute(
          path: Routes.createVaultRelative,
          builder: (context, state) => ChangeNotifierProvider(
            create: (context) => CreateVaultViewModel(
              vaultSetupUseCase: context.read(),
              linkRepository: context.read(),
            ),
            builder: (context, _) =>
                CreateVaultScreen(viewModel: context.read()),
          ),
        ),
        GoRoute(
          path: Routes.restoreVaultRelative,
          builder: (context, state) => ChangeNotifierProvider(
            create: (context) => RestoreVaultViewModel(
              backupRepository: context.read(),
              vaultSetupUseCase: context.read(),
              autoLockRepository: context.read(),
            ),
            builder: (context, _) =>
                RestoreVaultScreen(viewModel: context.read()),
          ),
        ),
        GoRoute(
          path: Routes.joinVaultRelative,
          builder: (context, state) => ChangeNotifierProvider(
            create: (context) => JoinVaultViewModel(
              vaultSetupUseCase: context.read(),
              syncRepository: context.read(),
              scanQrUseCase: context.read(),
              serverLinkRepository: context.read(),
              clipboardRepository: context.read(),
            ),
            builder: (context, _) =>
                JoinVaultScreen(viewModel: context.read()),
          ),
        ),
      ],
    ),
    GoRoute(
      path: Routes.vaultJoined,
      builder: (context, state) => _settings(
        (viewModel) => VaultJoinedScreen(
          deviceName: state.extra as String? ?? '',
          viewModel: viewModel,
        ),
      ),
    ),
    GoRoute(
      path: Routes.vaultRestored,
      builder: (context, state) => _settings(
        (viewModel) => VaultRestoredScreen(
          result: state.extra! as ImportResult,
          viewModel: viewModel,
        ),
      ),
    ),
    GoRoute(
      path: Routes.emergencyKit,
      builder: (context, state) => ChangeNotifierProvider(
        create: (context) => EmergencyKitViewModel(
          secretKeyReadUseCase: context.read(),
          sessionRepository: context.read(),
          screenProtectionRepository: context.read(),
          clipboardRepository: context.read(),
          emergencyKitRepository: context.read(),
          autoLockRepository: context.read(),
        ),
        builder: (context, _) => EmergencyKitScreen(viewModel: context.read()),
      ),
    ),
    GoRoute(
      path: Routes.unlock,
      builder: (context, state) => ChangeNotifierProvider(
        create: (context) => UnlockViewModel(
          vaultUnlockUseCase: context.read(),
          biometricUnlockUseCase: context.read(),
          biometricRepository: context.read(),
          syncRepository: context.read(),
        ),
        builder: (context, _) => UnlockScreen(viewModel: context.read()),
      ),
    ),
    GoRoute(
      path: Routes.newItem,
      pageBuilder: (context, state) => _page(
        state,
        modal: true,
        ChangeNotifierProvider(
          create: (context) => ItemEditViewModel(
            folderId: state.uri.queryParameters[Routes.folderParameter],
            itemRepository: context.read(),
            folderRepository: context.read(),
            autoLockRepository: context.read(),
            screenProtectionRepository: context.read(),
            credentialsRepository: context.read(),
          ),
          builder: (context, _) => ItemEditScreen(viewModel: context.read()),
        ),
      ),
    ),
    GoRoute(
      path: Routes.editItemPattern,
      pageBuilder: (context, state) => _page(
        state,
        modal: true,
        ChangeNotifierProvider(
          create: (context) => ItemEditViewModel(
            itemId: state.pathParameters[Routes.itemId],
            itemRepository: context.read(),
            folderRepository: context.read(),
            autoLockRepository: context.read(),
            screenProtectionRepository: context.read(),
            credentialsRepository: context.read(),
          ),
          builder: (context, _) => ItemEditScreen(viewModel: context.read()),
        ),
      ),
    ),
    GoRoute(
      path: Routes.itemPattern,
      pageBuilder: (context, state) => _page(
        state,
        ChangeNotifierProvider(
          create: (context) => ItemDetailsViewModel(
            itemId: state.pathParameters[Routes.itemId]!,
            itemRepository: context.read(),
            folderRepository: context.read(),
            itemCopyUseCase: context.read(),
            keyFileRepository: context.read(),
            linkRepository: context.read(),
            screenProtectionRepository: context.read(),
            sessionRepository: context.read(),
            autoLockRepository: context.read(),
            credentialsRepository: context.read(),
          ),
          builder: (context, _) => ItemDetailsScreen(
            viewModel: context.read(),
            openedFrom: state.extra as String?,
          ),
        ),
      ),
    ),
    GoRoute(
      path: Routes.move,
      pageBuilder: (context, state) => _page<MoveOutcome>(
        state,
        modal: true,
        ChangeNotifierProvider(
          create: (context) => MoveViewModel(
            ids: state.extra! as List<String>,
            itemRepository: context.read(),
            folderRepository: context.read(),
            autoLockRepository: context.read(),
          ),
          builder: (context, _) => MoveScreen(viewModel: context.read()),
        ),
      ),
    ),
    GoRoute(
      path: Routes.changePassword,
      pageBuilder: (context, state) => _page<bool>(
        state,
        ChangeNotifierProvider(
          create: (context) => PasswordChangeViewModel(
            passwordChangeUseCase: context.read(),
            autoLockRepository: context.read(),
            biometricRepository: context.read(),
          ),
          builder: (context, _) =>
              PasswordChangeScreen(viewModel: context.read()),
        ),
      ),
    ),
    GoRoute(
      path: Routes.exportBackup,
      pageBuilder: (context, state) => _page<ExportResult>(
        state,
        modal: true,
        ChangeNotifierProvider(
          create: (context) => BackupExportViewModel(
            backupExportUseCase: context.read(),
            autoLockRepository: context.read(),
          ),
          builder: (context, _) =>
              BackupExportScreen(viewModel: context.read()),
        ),
      ),
    ),
    if (!_isDesktop)
      GoRoute(
        path: Routes.importBackup,
        pageBuilder: (context, state) =>
            _page(state, modal: true, _backupImport()),
      ),
    if (!_isDesktop)
      GoRoute(
        path: Routes.importForeign,
        pageBuilder: (context, state) => _page(
          state,
          modal: true,
          _importForeign((context, id) => context.go(Routes.folder(id))),
        ),
      ),
    if (!_isDesktop)
      GoRoute(
        path: Routes.secretKey,
        pageBuilder: (context, state) => _page(state, _secretKey()),
      ),
    if (!_isDesktop)
      GoRoute(
        path: Routes.passkeys,
        pageBuilder: (context, state) => _page(state, _passkeys()),
      ),
    if (!_isDesktop)
      GoRoute(
        path: Routes.sync,
        pageBuilder: (context, state) => _page(state, _sync()),
      ),
    if (!_isDesktop)
      GoRoute(
        path: Routes.setUpSync,
        pageBuilder: (context, state) =>
            _page<bool>(state, modal: true, _syncSetup()),
      ),
    if (!_isDesktop)
      GoRoute(
        path: Routes.syncDevices,
        pageBuilder: (context, state) => _page(state, _devices()),
      ),
    if (!_isDesktop)
      GoRoute(
        path: Routes.conflicts,
        pageBuilder: (context, state) => _page(
          state,
          ChangeNotifierProvider(
            create: (context) =>
                ConflictsViewModel(conflictRepository: context.read()),
            builder: (context, _) =>
                ConflictsScreen(viewModel: context.read()),
          ),
        ),
      ),
    if (!_isDesktop)
      GoRoute(
        path: Routes.conflictPattern,
        pageBuilder: (context, state) => _page<ConflictChoice>(
          state,
          modal: true,
          ChangeNotifierProvider(
            create: (context) => ConflictViewModel(
              copyId: state.pathParameters[Routes.conflictParameter]!,
              conflictRepository: context.read(),
              itemRepository: context.read(),
              folderRepository: context.read(),
              screenProtectionRepository: context.read(),
              sessionRepository: context.read(),
            ),
            builder: (context, _) => ConflictScreen(viewModel: context.read()),
          ),
        ),
      ),
    if (!_isDesktop)
      GoRoute(
        path: Routes.serverPin,
        pageBuilder: (context, state) => _page<bool>(state, _serverPin()),
      ),
    StatefulShellRoute(
      navigatorContainerBuilder: (context, navigationShell, children) =>
          TabStack(index: navigationShell.currentIndex, children: children),
      builder: (context, state, navigationShell) => ChangeNotifierProvider(
        create: (context) => VaultViewModel(
          itemRepository: context.read(),
          folderRepository: context.read(),
          conflictRepository: context.read(),
          sessionRepository: context.read(),
          syncRepository: context.read(),
        ),
        builder: (context, _) => AppShell(
          viewModel: context.read(),
          navigationShell: navigationShell,
        ),
      ),
      // In the order of [AppSection].
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.vault,
              builder: (context, state) =>
                  VaultScreen(viewModel: context.read()),
              routes: [
                GoRoute(
                  path: Routes.allItemsRelative,
                  pageBuilder: (context, state) => _page(
                    state,
                    ChangeNotifierProvider(
                      create: (context) => AllItemsViewModel(
                        itemRepository: context.read(),
                        folderRepository: context.read(),
                        settingsRepository: context.read(),
                      ),
                      builder: (context, _) =>
                          AllItemsScreen(viewModel: context.read()),
                    ),
                  ),
                ),
                GoRoute(
                  path: Routes.searchRelative,
                  pageBuilder: (context, state) => _page(
                    state,
                    ChangeNotifierProvider(
                      create: (context) => SearchViewModel(
                        folderId:
                            state.uri.queryParameters[Routes.folderParameter],
                        itemRepository: context.read(),
                        folderRepository: context.read(),
                        autoLockRepository: context.read(),
                      ),
                      builder: (context, _) =>
                          SearchScreen(viewModel: context.read()),
                    ),
                  ),
                ),
                GoRoute(
                  path: Routes.folderRelative,
                  pageBuilder: (context, state) => _page(
                    state,
                    ChangeNotifierProvider(
                      // Going from one folder to another keeps the page.
                      key: ValueKey(
                        state.pathParameters[Routes.folderParameter],
                      ),
                      create: (context) => FolderViewModel(
                        folderId:
                            state.pathParameters[Routes.folderParameter]!,
                        itemRepository: context.read(),
                        folderRepository: context.read(),
                      ),
                      builder: (context, _) => FolderScreen(
                        viewModel: context.read(),
                        openedFrom: state.extra as String?,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.generator,
              builder: (context, state) => GeneratorProvider(
                builder: (context, viewModel) =>
                    GeneratorScreen(viewModel: viewModel),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.settings,
              builder: (context, state) => _settings(
                (viewModel) => SettingsScreen(viewModel: viewModel),
              ),
              routes: [
                if (_isDesktop)
                  GoRoute(
                    path: Routes.importBackupRelative,
                    pageBuilder: (context, state) => NoTransitionPage(
                      key: state.pageKey,
                      child: _backupImport(),
                    ),
                  ),
                if (_isDesktop)
                  GoRoute(
                    path: Routes.importForeignRelative,
                    pageBuilder: (context, state) => NoTransitionPage(
                      key: state.pageKey,
                      child: _importForeign(_openFolderDesktop),
                    ),
                  ),
                if (_isDesktop)
                  GoRoute(
                    path: Routes.secretKeyRelative,
                    pageBuilder: (context, state) => NoTransitionPage(
                      key: state.pageKey,
                      child: _secretKey(),
                    ),
                  ),
                if (_isDesktop)
                  GoRoute(
                    path: Routes.passkeysRelative,
                    pageBuilder: (context, state) => NoTransitionPage(
                      key: state.pageKey,
                      child: _passkeys(),
                    ),
                  ),
                if (_isDesktop)
                  GoRoute(
                    path: Routes.syncRelative,
                    pageBuilder: (context, state) => NoTransitionPage(
                      key: state.pageKey,
                      child: _sync(),
                    ),
                    routes: [
                      GoRoute(
                        path: Routes.setUpSyncRelative,
                        pageBuilder: (context, state) => NoTransitionPage(
                          key: state.pageKey,
                          child: _syncSetup(),
                        ),
                      ),
                      GoRoute(
                        path: Routes.syncDevicesRelative,
                        pageBuilder: (context, state) => NoTransitionPage(
                          key: state.pageKey,
                          child: _devices(),
                        ),
                      ),
                      GoRoute(
                        path: Routes.serverPinRelative,
                        pageBuilder: (context, state) => NoTransitionPage(
                          key: state.pageKey,
                          child: _serverPin(),
                        ),
                      ),
                    ],
                  ),
                GoRoute(
                  path: Routes.autoLockRelative,
                  pageBuilder: (context, state) => _page(
                    state,
                    _settings(
                      (viewModel) => AutoLockScreenIos(viewModel: viewModel),
                    ),
                  ),
                ),
                GoRoute(
                  path: Routes.clearClipboardRelative,
                  pageBuilder: (context, state) => _page(
                    state,
                    _settings(
                      (viewModel) =>
                          ClearClipboardScreenIos(viewModel: viewModel),
                    ),
                  ),
                ),
                GoRoute(
                  path: Routes.themeRelative,
                  pageBuilder: (context, state) => _page(
                    state,
                    _settings(
                      (viewModel) => ThemeScreenIos(viewModel: viewModel),
                    ),
                  ),
                ),
                GoRoute(
                  path: Routes.licensesRelative,
                  pageBuilder: (context, state) => _page(
                    state,
                    ChangeNotifierProvider(
                      create: (_) => LicensesViewModel(),
                      builder: (context, _) =>
                          LicensesScreenIos(viewModel: context.read()),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);

bool get _isDesktop => switch (defaultTargetPlatform) {
  TargetPlatform.macOS ||
  TargetPlatform.linux ||
  TargetPlatform.windows => true,
  _ => false,
};

Widget _settings(Widget Function(SettingsViewModel) builder) =>
    ChangeNotifierProvider(
      create: (context) => SettingsViewModel(
        settingsRepository: context.read(),
        autoLockRepository: context.read(),
        clipboardRepository: context.read(),
        screenProtectionRepository: context.read(),
        sessionRepository: context.read(),
        biometricRepository: context.read(),
        syncRepository: context.read(),
        credentialsRepository: context.read(),
        linkRepository: context.read(),
      ),
      builder: (context, _) => builder(context.read()),
    );

Widget _backupImport() => ChangeNotifierProvider(
  create: (context) => BackupImportViewModel(
    backupRepository: context.read(),
    backupImportUseCase: context.read(),
    autoLockRepository: context.read(),
  ),
  builder: (context, _) => BackupImportScreen(viewModel: context.read()),
);

Widget _importForeign(
  void Function(BuildContext context, String id) onOpenFolder,
) => ChangeNotifierProvider(
  create: (context) => ImportForeignViewModel(
    importForeignRepository: context.read(),
    autoLockRepository: context.read(),
  ),
  builder: (context, _) => ImportForeignScreen(
    viewModel: context.read(),
    onOpenFolder: (id) => onOpenFolder(context, id),
  ),
);

Widget _passkeys() => ChangeNotifierProvider(
  create: (context) => PasskeysViewModel(
    credentialsRepository: context.read(),
    settingsRepository: context.read(),
  ),
  builder: (context, _) => PasskeysScreen(viewModel: context.read()),
);

Widget _secretKey() => ChangeNotifierProvider(
  create: (context) => SecretKeyViewModel(
    secretKeyReadUseCase: context.read(),
    sessionRepository: context.read(),
    screenProtectionRepository: context.read(),
    clipboardRepository: context.read(),
    emergencyKitRepository: context.read(),
    autoLockRepository: context.read(),
    settingsRepository: context.read(),
  ),
  builder: (context, _) => SecretKeyScreen(viewModel: context.read()),
);

Widget _sync() => ChangeNotifierProvider(
  create: (context) => SyncViewModel(
    syncRepository: context.read(),
    sessionRepository: context.read(),
    clipboardRepository: context.read(),
    conflictRepository: context.read(),
  ),
  builder: (context, _) => SyncScreen(viewModel: context.read()),
);

Widget _syncSetup() => ChangeNotifierProvider(
  create: (context) => SyncEnableViewModel(
    syncRepository: context.read(),
    syncEnableUseCase: context.read(),
    scanQrUseCase: context.read(),
    serverLinkRepository: context.read(),
    clipboardRepository: context.read(),
  ),
  builder: (context, _) =>
      SyncSetupScreen(viewModel: context.read<SyncEnableViewModel>()),
);

Widget _devices() => ChangeNotifierProvider(
  create: (context) => DevicesViewModel(syncRepository: context.read()),
  builder: (context, _) => DevicesScreen(viewModel: context.read()),
);

Widget _serverPin() => ChangeNotifierProvider(
  create: (context) => ServerPinViewModel(
    syncRepository: context.read(),
    autoLockRepository: context.read(),
  ),
  builder: (context, _) => ServerPinScreen(viewModel: context.read()),
);

/// Leaves a page of the settings for a folder in the vault.
void _openFolderDesktop(BuildContext context, String id) {
  final router = GoRouter.of(context);
  context.read<VaultViewModel>().openFolder(id);
  router.go(Routes.settings);
  // The settings only forget the page if they are shown before.
  WidgetsBinding.instance.addPostFrameCallback((_) => router.go(Routes.vault));
}

/// A page with the platform's own transition. A [modal] page slides up.
Page<T> _page<T>(GoRouterState state, Widget child, {bool modal = false}) =>
    defaultTargetPlatform == TargetPlatform.iOS
    ? CupertinoPage(key: state.pageKey, fullscreenDialog: modal, child: child)
    : MaterialPage(key: state.pageKey, fullscreenDialog: modal, child: child);

/// Where to go instead of [location], or null to stay.
///
/// Creating or restoring a vault changes the state before it is done, so those
/// screens move on by themselves.
String? redirectFor(VaultState state, String location) {
  final target = switch (state) {
    VaultState.unknown => Routes.start,
    _
        when location == Routes.createVault ||
            location == Routes.restoreVault ||
            location == Routes.joinVault =>
      location,
    VaultState.none => Routes.welcome,
    VaultState.locked => Routes.unlock,
    VaultState.unlocked => switch (location) {
      Routes.start || Routes.welcome => Routes.vault,
      _ => location,
    },
  };
  return target == location ? null : target;
}
