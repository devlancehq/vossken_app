import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../config/app_version.dart';
import '../../../../domain/models/item/item_icon.dart';
import '../../../../domain/models/settings/app_theme_mode.dart';
import '../../../../domain/models/settings/auto_lock.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/biometric_text.dart';
import '../../../core/item_icons.dart';
import '../../../core/ui/biometric_icon.dart';
import '../../../core/ui/desktop/error_toast_desktop.dart';
import '../../../core/ui/desktop/grouped_list_desktop.dart';
import '../../../core/ui/desktop/shortcut_desktop.dart';
import '../../view_models/settings_viewmodel.dart';
import '../settings_text.dart';
import '../settings_view.dart';
import 'backup_export_dialog_desktop.dart';
import 'biometric_enable_dialog_desktop.dart';
import 'choice_dialog_desktop.dart';
import 'licenses_dialog_desktop.dart';
import 'password_change_dialog_desktop.dart';
import 'vault_delete_dialog_desktop.dart';

/// The settings next to the sidebar.
class SettingsScreenDesktop extends StatelessWidget {
  const SettingsScreenDesktop({super.key, required this.viewModel});

  final SettingsViewModel viewModel;

  Future<void> _changeBiometrics(BuildContext context, bool isOn) async {
    if (!isOn) return viewModel.turnOffBiometrics.execute();
    final error = await showBiometricEnableDialogDesktop(
      context,
      viewModel.biometricKind,
    );
    if (error != null && context.mounted) showErrorDesktop(context, error);
  }

  Future<void> _changePassword(BuildContext context) async {
    final isChanged = await showPasswordChangeDialogDesktop(context);
    if (isChanged != true || !context.mounted) return;
    showMessageDesktop(context, context.l10n.passwordChangeDone);
  }

  Future<void> _exportBackup(BuildContext context) async {
    final result = await showBackupExportDialogDesktop(context);
    if (result == null || !context.mounted) return;
    final l10n = context.l10n;
    showMessageDesktop(context, result.warning(l10n) ?? l10n.backupExportDone);
  }

  Future<void> _deleteVault(BuildContext context) async {
    final exportsFirst = await showVaultDeleteDialogDesktop(
      context,
      lastBackup: viewModel.lastBackup,
      syncHost: viewModel.syncHost,
    );
    if (exportsFirst == true && context.mounted) await _exportBackup(context);
  }

  Future<void> _pickAutoLock(BuildContext context) async {
    final l10n = context.l10n;
    final choice = await showChoiceDialogDesktop(
      context,
      title: l10n.settingsAutoLock,
      note: l10n.settingsAutoLockNoteDesktop,
      values: AutoLock.values,
      current: viewModel.autoLock,
      label: (value) => value.label(l10n),
    );
    if (choice != null) await viewModel.setAutoLock.execute(choice);
  }

  Future<void> _pickTheme(BuildContext context) async {
    final l10n = context.l10n;
    final choice = await showChoiceDialogDesktop(
      context,
      title: l10n.settingsTheme,
      note: l10n.settingsThemeNoteDesktop,
      values: const [
        AppThemeMode.system,
        AppThemeMode.light,
        AppThemeMode.dark,
      ],
      current: viewModel.themeMode,
      label: (value) => value.label(l10n),
    );
    if (choice != null) await viewModel.setThemeMode.execute(choice);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final l10n = context.l10n;
    const chevron = Icon(LucideIcons.chevronRight, size: 16);
    return SettingsView(
      viewModel: viewModel,
      onError: showErrorDesktop,
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 24,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.settingsTitle,
                    style: theme.textTheme.h3.copyWith(
                      fontSize: 28,
                      height: 36 / 28,
                      color: theme.colorScheme.foreground,
                    ),
                  ),
                ),
                GroupedListDesktop(
                  title: l10n.syncTitle,
                  children: [
                    GroupedRowDesktop(
                      icon: LucideIcons.refreshCw,
                      title: l10n.syncTitle,
                      details: syncSummary(l10n, viewModel),
                      trailing: chevron,
                      onPressed: () => context.go(Routes.sync),
                    ),
                  ],
                ),
                GroupedListDesktop(
                  title: l10n.settingsBackup,
                  children: [
                    GroupedRowDesktop(
                      icon: LucideIcons.fileUp,
                      title: l10n.backupExportTitle,
                      details: lastBackupText(l10n, viewModel.lastBackup),
                      trailing: chevron,
                      onPressed: () => unawaited(_exportBackup(context)),
                    ),
                    GroupedRowDesktop(
                      icon: LucideIcons.archiveRestore,
                      title: l10n.backupImportTitle,
                      details: l10n.backupImportRowText,
                      trailing: chevron,
                      onPressed: () => context.go(Routes.importBackup),
                    ),
                    GroupedRowDesktop(
                      icon: LucideIcons.import,
                      title: l10n.foreignImportTitle,
                      details: l10n.foreignImportRowText,
                      trailing: chevron,
                      onPressed: () => context.go(Routes.importForeign),
                    ),
                  ],
                ),
                GroupedListDesktop(
                  title: l10n.settingsSecurity,
                  children: [
                    GroupedRowDesktop(
                      icon: LucideIcons.lock,
                      title: l10n.settingsLock,
                      trailing: KeyDesktop(commandShortcutLabel('L')),
                      onPressed: viewModel.lock.execute,
                    ),
                    if (viewModel.hasBiometrics)
                      GroupedRowDesktop.toggle(
                        icon: biometricIcon(viewModel.biometricKind),
                        title: l10n.unlockBiometricAction(
                          viewModel.biometricKind.name,
                        ),
                        details: viewModel.canChangeBiometrics
                            ? l10n.settingsBiometricText
                            : viewModel.biometricKind.notEnrolled(l10n),
                        value: viewModel.isBiometricUnlockOn,
                        onChanged: viewModel.canChangeBiometrics
                            ? (isOn) =>
                                  unawaited(_changeBiometrics(context, isOn))
                            : null,
                      ),
                    if (viewModel.showsProvider)
                      GroupedRowDesktop(
                        icon: ItemIcon.passkey.desktop,
                        title: l10n.autofillPasskeysTitle,
                        details: viewModel.isSystemTooOld
                            ? l10n.autofillNeedsMacos
                            : viewModel.isPasskeyProviderOn
                            ? l10n.passkeysOn
                            : l10n.passkeysOff,
                        trailing: chevron,
                        onPressed: () => context.go(Routes.passkeys),
                      ),
                    GroupedRowDesktop(
                      icon: LucideIcons.rectangleEllipsis,
                      title: l10n.passwordChangeTitle,
                      trailing: chevron,
                      onPressed: () => unawaited(_changePassword(context)),
                    ),
                    GroupedRowDesktop(
                      icon: LucideIcons.keyRound,
                      title: l10n.emergencyKitSecretKey,
                      trailing: chevron,
                      onPressed: () => context.go(Routes.secretKey),
                    ),
                    GroupedRowDesktop(
                      icon: LucideIcons.timer,
                      title: l10n.settingsAutoLock,
                      details: viewModel.autoLock.details(l10n),
                      trailing: chevron,
                      onPressed: () => unawaited(_pickAutoLock(context)),
                    ),
                    GroupedRowDesktop.toggle(
                      icon: LucideIcons.monitorOff,
                      title: l10n.settingsScreenshotsDesktop,
                      details: l10n.settingsScreenshotsTextDesktop,
                      value: viewModel.blockScreenshots,
                      onChanged: viewModel.setBlockScreenshots.execute,
                    ),
                  ],
                ),
                GroupedListDesktop(
                  title: l10n.settingsAppearance,
                  children: [
                    GroupedRowDesktop(
                      icon: LucideIcons.sunMoon,
                      title: l10n.settingsTheme,
                      details: viewModel.themeMode.label(l10n),
                      trailing: chevron,
                      onPressed: () => unawaited(_pickTheme(context)),
                    ),
                  ],
                ),
                GroupedListDesktop(
                  title: l10n.settingsAbout,
                  children: [
                    GroupedRowDesktop(
                      icon: LucideIcons.info,
                      title: l10n.appTitle,
                      details: l10n.settingsVersion(appVersion),
                    ),
                    GroupedRowDesktop(
                      icon: LucideIcons.shield,
                      title: l10n.settingsPrivacyPolicy,
                      trailing: const Icon(LucideIcons.externalLink, size: 16),
                      onPressed: () =>
                          unawaited(viewModel.openPrivacyPolicy.execute()),
                    ),
                    GroupedRowDesktop(
                      icon: LucideIcons.fileText,
                      title: l10n.settingsLicenses,
                      trailing: chevron,
                      onPressed: () =>
                          unawaited(showLicensesDialogDesktop(context)),
                    ),
                  ],
                ),
                GroupedListDesktop(
                  children: [
                    GroupedRowDesktop(
                      icon: LucideIcons.trash2,
                      title: l10n.vaultDeleteRowDesktop,
                      isDestructive: true,
                      onPressed: () => unawaited(_deleteVault(context)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
