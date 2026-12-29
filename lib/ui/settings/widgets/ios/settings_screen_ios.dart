import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/app_version.dart';
import '../../../../domain/models/backup/export_result.dart';
import '../../../../domain/models/item/item_icon.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/biometric_text.dart';
import '../../../core/item_icons.dart';
import '../../../core/ui/biometric_icon.dart';
import '../../../core/ui/ios/error_dialog_ios.dart';
import '../../../core/ui/ios/icon_list_tile_ios.dart';
import '../../view_models/settings_viewmodel.dart';
import '../settings_text.dart';
import '../settings_view.dart';
import 'biometric_enable_dialog_ios.dart';
import 'settings_section_ios.dart';
import 'vault_delete_dialog_ios.dart';

class SettingsScreenIos extends StatelessWidget {
  const SettingsScreenIos({super.key, required this.viewModel});

  final SettingsViewModel viewModel;

  Future<void> _changeBiometrics(BuildContext context, bool isOn) async {
    if (!isOn) return viewModel.turnOffBiometrics.execute();
    final error = await showBiometricEnableDialogIos(
      context,
      viewModel.biometricKind,
    );
    if (error != null && context.mounted) {
      unawaited(showErrorIos(context, error));
    }
  }

  Future<void> _changePassword(BuildContext context) async {
    final isChanged = await context.push<bool>(Routes.changePassword);
    if (isChanged != true || !context.mounted) return;
    final l10n = context.l10n;
    await showMessageIos(
      context,
      title: l10n.passwordChangeDone,
      message: l10n.passwordChangeDoneText,
    );
  }

  Future<void> _exportBackup(BuildContext context) async {
    final result = await context.push<ExportResult>(Routes.exportBackup);
    if (result == null || !context.mounted) return;
    final l10n = context.l10n;
    await showMessageIos(
      context,
      title: l10n.backupExportDone,
      message: result.warning(l10n) ?? l10n.backupExportDoneText,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    VoidCallback open(String route) =>
        () => unawaited(context.push(route));
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      child: SettingsView(
        viewModel: viewModel,
        onError: showErrorIos,
        builder: (context) => CustomScrollView(
          slivers: [
            CupertinoSliverNavigationBar(
              largeTitle: Text(l10n.settingsTitle),
              // The tabs would fight over one shared transition.
              transitionBetweenRoutes: false,
            ),
            SliverSafeArea(
              top: false,
              sliver: SliverPadding(
                padding: const EdgeInsets.only(top: 8, bottom: 16),
                sliver: SliverList.list(
                  children: [
                    SettingsSectionIos(
                      title: l10n.syncTitle,
                      children: [
                        IconListTileIos(
                          icon: CupertinoIcons.arrow_2_circlepath,
                          title: l10n.syncTitle,
                          subtitle: syncSummary(l10n, viewModel),
                          onTap: open(Routes.sync),
                        ),
                      ],
                    ),
                    SettingsSectionIos(
                      title: l10n.settingsBackup,
                      children: [
                        IconListTileIos(
                          icon: CupertinoIcons.square_arrow_up,
                          title: l10n.backupExportTitle,
                          subtitle: lastBackupText(l10n, viewModel.lastBackup),
                          onTap: () => unawaited(_exportBackup(context)),
                        ),
                        IconListTileIos(
                          icon: CupertinoIcons.square_arrow_down,
                          title: l10n.backupImportTitle,
                          subtitle: l10n.backupImportRowText,
                          onTap: open(Routes.importBackup),
                        ),
                        IconListTileIos(
                          icon: CupertinoIcons.tray_arrow_down,
                          title: l10n.foreignImportTitle,
                          subtitle: l10n.foreignImportRowText,
                          onTap: open(Routes.importForeign),
                        ),
                      ],
                    ),
                    SettingsSectionIos(
                      title: l10n.settingsSecurity,
                      note: l10n.settingsScreenNoteIos,
                      children: [
                        IconListTileIos(
                          icon: CupertinoIcons.lock,
                          title: l10n.settingsLock,
                          subtitle: null,
                          showChevron: false,
                          onTap: viewModel.lock.execute,
                        ),
                        if (viewModel.hasBiometrics)
                          IconListTileIos(
                            icon: biometricIcon(viewModel.biometricKind),
                            title: l10n.unlockBiometricAction(
                              viewModel.biometricKind.name,
                            ),
                            subtitle: viewModel.canChangeBiometrics
                                ? l10n.settingsBiometricText
                                : viewModel.biometricKind.notEnrolled(l10n),
                            trailing: CupertinoSwitch(
                              value: viewModel.isBiometricUnlockOn,
                              onChanged: viewModel.canChangeBiometrics
                                  ? (isOn) => unawaited(
                                      _changeBiometrics(context, isOn),
                                    )
                                  : null,
                            ),
                          ),
                        if (viewModel.showsProvider)
                          IconListTileIos(
                            icon: ItemIcon.passkey.ios,
                            title: l10n.autofillPasskeysTitle,
                            subtitle: viewModel.isSystemTooOld
                                ? l10n.autofillNeedsIos
                                : viewModel.isPasskeyProviderOn
                                ? l10n.passkeysOn
                                : l10n.passkeysOff,
                            onTap: open(Routes.passkeys),
                          ),
                        IconListTileIos(
                          icon: CupertinoIcons.lock_rotation,
                          title: l10n.passwordChangeTitle,
                          subtitle: null,
                          onTap: () => unawaited(_changePassword(context)),
                        ),
                        IconListTileIos(
                          icon: CupertinoIcons.lock_shield,
                          title: l10n.emergencyKitSecretKey,
                          subtitle: null,
                          onTap: open(Routes.secretKey),
                        ),
                        IconListTileIos(
                          icon: CupertinoIcons.clock,
                          title: l10n.settingsAutoLock,
                          subtitle: viewModel.autoLock.details(l10n),
                          onTap: open(Routes.autoLock),
                        ),
                        IconListTileIos(
                          icon: CupertinoIcons.doc_on_clipboard,
                          title: l10n.settingsClipboard,
                          subtitle: viewModel.clipboardExpiry.details(l10n),
                          onTap: open(Routes.clearClipboard),
                        ),
                      ],
                    ),
                    SettingsSectionIos(
                      title: l10n.settingsAppearance,
                      children: [
                        IconListTileIos(
                          icon: CupertinoIcons.circle_lefthalf_fill,
                          title: l10n.settingsTheme,
                          subtitle: viewModel.themeMode.label(l10n),
                          onTap: open(Routes.theme),
                        ),
                      ],
                    ),
                    SettingsSectionIos(
                      title: l10n.settingsAbout,
                      children: [
                        IconListTileIos(
                          icon: CupertinoIcons.info_circle,
                          title: l10n.appTitle,
                          subtitle: l10n.settingsVersion(appVersion),
                        ),
                        IconListTileIos(
                          icon: CupertinoIcons.shield,
                          title: l10n.settingsPrivacyPolicy,
                          subtitle: null,
                          trailing: Icon(
                            CupertinoIcons.arrow_up_right_square,
                            size: 18,
                            color: CupertinoColors.systemGrey2.resolveFrom(
                              context,
                            ),
                          ),
                          onTap: () =>
                              unawaited(viewModel.openPrivacyPolicy.execute()),
                        ),
                        IconListTileIos(
                          icon: CupertinoIcons.doc_text,
                          title: l10n.settingsLicenses,
                          subtitle: null,
                          onTap: open(Routes.licenses),
                        ),
                      ],
                    ),
                    SettingsSectionIos(
                      children: [
                        IconListTileIos(
                          icon: CupertinoIcons.trash,
                          title: l10n.vaultDeleteRow,
                          subtitle: null,
                          isDestructive: true,
                          showChevron: false,
                          onTap: () => unawaited(
                            showVaultDeleteDialogIos(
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
          ],
        ),
      ),
    );
  }
}
