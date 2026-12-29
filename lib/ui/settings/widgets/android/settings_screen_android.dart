import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../config/app_version.dart';
import '../../../../domain/models/backup/export_result.dart';
import '../../../../domain/models/credentials/provider_status.dart';
import '../../../../domain/models/settings/app_theme_mode.dart';
import '../../../../domain/models/settings/auto_lock.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/biometric_text.dart';
import '../../../core/ui/android/biometric_icon_android.dart';
import '../../../core/ui/android/error_snack_bar_android.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../view_models/settings_viewmodel.dart';
import '../settings_text.dart';
import '../settings_view.dart';
import 'biometric_enable_dialog_android.dart';
import 'choice_dialog_android.dart';
import 'vault_delete_dialog_android.dart';

class SettingsScreenAndroid extends StatelessWidget {
  const SettingsScreenAndroid({super.key, required this.viewModel});

  final SettingsViewModel viewModel;

  Future<void> _changeBiometrics(BuildContext context, bool isOn) async {
    if (!isOn) return viewModel.turnOffBiometrics.execute();
    final error = await showBiometricEnableDialogAndroid(
      context,
      viewModel.biometricKind,
    );
    if (error != null && context.mounted) showErrorAndroid(context, error);
  }

  Future<void> _changePassword(BuildContext context) async {
    final isChanged = await context.push<bool>(Routes.changePassword);
    if (isChanged != true || !context.mounted) return;
    showMessageAndroid(context, context.l10n.passwordChangeDone);
  }

  Future<void> _exportBackup(BuildContext context) async {
    final result = await context.push<ExportResult>(Routes.exportBackup);
    if (result == null || !context.mounted) return;
    final l10n = context.l10n;
    showMessageAndroid(context, result.warning(l10n) ?? l10n.backupExportDone);
  }

  Future<void> _pickAutoLock(BuildContext context) async {
    final l10n = context.l10n;
    final choice = await showChoiceDialogAndroid(
      context,
      title: l10n.settingsAutoLock,
      note: l10n.settingsAutoLockNote,
      values: AutoLock.values,
      current: viewModel.autoLock,
      label: (value) => value.label(l10n),
    );
    if (choice != null) await viewModel.setAutoLock.execute(choice);
  }

  Future<void> _pickTheme(BuildContext context) async {
    final l10n = context.l10n;
    final choice = await showChoiceDialogAndroid(
      context,
      title: l10n.settingsTheme,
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
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: SettingsView(
        viewModel: viewModel,
        onError: showErrorAndroid,
        builder: (context) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GroupedListHeader(l10n.syncTitle),
              GroupedList(
                children: [
                  ListTile(
                    leading: const GroupedListIcon(Icons.sync),
                    title: Text(l10n.syncTitle),
                    subtitle: Text(syncSummary(l10n, viewModel)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => unawaited(context.push(Routes.sync)),
                  ),
                ],
              ),
              GroupedListHeader(l10n.settingsBackup),
              GroupedList(
                children: [
                  ListTile(
                    leading: const GroupedListIcon(Icons.download_outlined),
                    title: Text(l10n.backupExportTitle),
                    subtitle: Text(
                      lastBackupText(l10n, viewModel.lastBackup),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => unawaited(_exportBackup(context)),
                  ),
                  ListTile(
                    leading: const GroupedListIcon(
                      Icons.upload_file_outlined,
                    ),
                    title: Text(l10n.backupImportTitle),
                    subtitle: Text(l10n.backupImportRowText),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => unawaited(context.push(Routes.importBackup)),
                  ),
                  ListTile(
                    leading: const GroupedListIcon(
                      Icons.move_to_inbox_outlined,
                    ),
                    title: Text(l10n.foreignImportTitle),
                    subtitle: Text(l10n.foreignImportRowText),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => unawaited(context.push(Routes.importForeign)),
                  ),
                ],
              ),
              GroupedListHeader(l10n.settingsSecurity),
              GroupedList(
                children: [
                  ListTile(
                    leading: const GroupedListIcon(Icons.lock_outline),
                    title: Text(l10n.settingsLock),
                    onTap: viewModel.lock.execute,
                  ),
                  if (viewModel.hasBiometrics)
                    SwitchListTile(
                      secondary: GroupedListIcon(
                        biometricIconAndroid(viewModel.biometricKind),
                      ),
                      title: Text(
                        l10n.unlockBiometricAction(
                          viewModel.biometricKind.name,
                        ),
                      ),
                      subtitle: Text(
                        viewModel.canChangeBiometrics
                            ? l10n.settingsBiometricText
                            : viewModel.biometricKind.notEnrolled(l10n),
                      ),
                      value: viewModel.isBiometricUnlockOn,
                      onChanged: viewModel.canChangeBiometrics
                          ? (isOn) =>
                                unawaited(_changeBiometrics(context, isOn))
                          : null,
                    ),
                  if (viewModel.showsProvider)
                    ListTile(
                      leading: const GroupedListIcon(
                        Icons.how_to_reg_outlined,
                      ),
                      title: Text(l10n.autofillPasskeysTitle),
                      subtitle: Text(
                        switch (viewModel.providerState) {
                          _ when viewModel.isSystemTooOld =>
                            l10n.autofillNeedsAndroid,
                          ProviderState.on => l10n.passkeysOn,
                          ProviderState.partly => l10n.autofillPartly,
                          ProviderState.off => l10n.passkeysOff,
                        },
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => unawaited(context.push(Routes.passkeys)),
                    ),
                  ListTile(
                    leading: const GroupedListIcon(Icons.password),
                    title: Text(l10n.passwordChangeTitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => unawaited(_changePassword(context)),
                  ),
                  ListTile(
                    leading: const GroupedListIcon(Icons.key_outlined),
                    title: Text(l10n.emergencyKitSecretKey),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => unawaited(context.push(Routes.secretKey)),
                  ),
                  ListTile(
                    leading: const GroupedListIcon(Icons.lock_clock_outlined),
                    title: Text(l10n.settingsAutoLock),
                    subtitle: Text(viewModel.autoLock.details(l10n)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => unawaited(_pickAutoLock(context)),
                  ),
                  SwitchListTile(
                    secondary: const GroupedListIcon(
                      Icons.screenshot_monitor_outlined,
                    ),
                    title: Text(l10n.settingsScreenshots),
                    subtitle: Text(
                      viewModel.canChangeScreenshots
                          ? l10n.settingsScreenshotsText
                          : l10n.settingsScreenshotsFixed,
                    ),
                    value: viewModel.blockScreenshots,
                    onChanged: viewModel.canChangeScreenshots
                        ? viewModel.setBlockScreenshots.execute
                        : null,
                  ),
                ],
              ),
              GroupedListHeader(l10n.settingsAppearance),
              GroupedList(
                children: [
                  ListTile(
                    leading: const GroupedListIcon(Icons.contrast),
                    title: Text(l10n.settingsTheme),
                    subtitle: Text(viewModel.themeMode.label(l10n)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => unawaited(_pickTheme(context)),
                  ),
                ],
              ),
              GroupedListHeader(l10n.settingsAbout),
              GroupedList(
                children: [
                  ListTile(
                    leading: const GroupedListIcon(Icons.info_outline),
                    title: Text(l10n.appTitle),
                    subtitle: Text(l10n.settingsVersion(appVersion)),
                  ),
                  ListTile(
                    leading: const GroupedListIcon(Icons.shield_outlined),
                    title: Text(l10n.settingsPrivacyPolicy),
                    trailing: const Icon(Icons.open_in_new),
                    onTap: () =>
                        unawaited(viewModel.openPrivacyPolicy.execute()),
                  ),
                  ListTile(
                    leading: const GroupedListIcon(Icons.description_outlined),
                    title: Text(l10n.settingsLicenses),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => showLicensePage(
                      context: context,
                      applicationName: l10n.appTitle,
                      applicationVersion: appVersion,
                      useRootNavigator: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              GroupedList(
                children: [
                  ListTile(
                    leading: GroupedListIcon(
                      Icons.delete_outline,
                      backgroundColor: colors.errorContainer,
                      foregroundColor: colors.onErrorContainer,
                    ),
                    title: Text(l10n.vaultDeleteRow),
                    textColor: colors.error,
                    onTap: () => unawaited(
                      showVaultDeleteDialogAndroid(
                        context,
                        lastBackup: viewModel.lastBackup,
                        syncHost: viewModel.syncHost,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
