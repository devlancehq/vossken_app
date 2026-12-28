import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../domain/models/sync/sync_phase.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/info_card.dart';
import '../../../core/ui/ios/action_button_ios.dart';
import '../../../core/ui/ios/bottom_bar_ios.dart';
import '../../../core/ui/ios/error_dialog_ios.dart';
import '../../../core/ui/ios/icon_list_tile_ios.dart';
import '../../../core/ui/ios/section_caption_ios.dart';
import '../../../core/ui/ios/state_card_ios.dart';
import '../../../core/ui/ios/titled_list_ios.dart';
import '../../view_models/sync_viewmodel.dart';
import '../sync_text.dart';
import '../sync_view.dart';
import 'sync_password_dialog_ios.dart';
import 'sync_turn_off_sheet_ios.dart';

class SyncScreenIos extends StatelessWidget {
  const SyncScreenIos({super.key, required this.viewModel});

  final SyncViewModel viewModel;

  @override
  Widget build(BuildContext context) => SyncView(
    viewModel: viewModel,
    confirmTurnOff: showSyncTurnOffSheetIos,
    onError: showErrorIos,
    askPassword: showSyncPasswordDialogIos,
    enterPin: (context) => unawaited(context.push(Routes.serverPin)),
    onMessage: (_, _) => unawaited(HapticFeedback.lightImpact()),
    builder: (context, view) {
      final l10n = context.l10n;
      final isOn = view.viewModel.isOn;
      return CupertinoPageScaffold(
        backgroundColor: CupertinoColors.systemGroupedBackground,
        navigationBar: CupertinoNavigationBar(
          // The tabs would fight over one shared transition.
          transitionBetweenRoutes: false,
          leading: CupertinoNavigationBarBackButton(
            previousPageTitle: l10n.settingsTitle,
            onPressed: () => Navigator.of(context).pop(),
          ),
          middle: Text(l10n.syncTitle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SafeArea(
                bottom: isOn,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: isOn ? _On(view) : const _Off(),
                ),
              ),
            ),
            if (!isOn)
              BottomBarIos(
                child: ActionButtonIos(
                  label: l10n.syncSetUpAction,
                  onPressed: () => unawaited(context.push(Routes.setUpSync)),
                ),
              ),
          ],
        ),
      );
    },
  );
}

class _Off extends StatelessWidget {
  const _Off();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 24,
      children: [
        StateCardIos(
          icon: CupertinoIcons.arrow_2_circlepath,
          background: CupertinoColors.systemFill.resolveFrom(context),
          foreground: CupertinoColors.secondaryLabel.resolveFrom(context),
          title: l10n.syncOffTitle,
          text: l10n.syncOffText,
        ),
        TitledListIos(
          title: l10n.syncHow,
          children: [
            IconListTileIos(
              icon: CupertinoIcons.lock,
              title: l10n.syncHowEncrypted,
              subtitle: l10n.syncHowEncryptedText,
            ),
            IconListTileIos(
              icon: CupertinoIcons.device_laptop,
              title: l10n.syncHowDevices,
              subtitle: l10n.syncHowDevicesText,
            ),
            IconListTileIos(
              icon: CupertinoIcons.xmark_circle,
              title: l10n.syncHowOff,
              subtitle: l10n.syncHowOffText,
            ),
          ],
        ),
      ],
    );
  }
}

class _On extends StatelessWidget {
  const _On(this.view);

  final SyncViewState view;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vossken = context.vosskenIos;
    final viewModel = view.viewModel;
    final (icon, background, foreground) = switch (viewModel.mood) {
      SyncMood.good => (
        CupertinoIcons.checkmark_circle,
        vossken.success.withValues(alpha: 0.12),
        vossken.success,
      ),
      SyncMood.busy => (
        CupertinoIcons.arrow_2_circlepath,
        CupertinoColors.systemFill.resolveFrom(context),
        CupertinoColors.label.resolveFrom(context),
      ),
      SyncMood.bad => (
        CupertinoIcons.exclamationmark_triangle,
        vossken.warningContainer,
        vossken.onWarningContainer,
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 24,
      children: [
        StateCardIos(
          icon: icon,
          background: background,
          foreground: foreground,
          title: viewModel.title(l10n),
          text: viewModel.details(context),
          action: switch (view.solution) {
            final solution? => CupertinoButton.filled(
              sizeStyle: CupertinoButtonSize.medium,
              onPressed: solution.onPressed,
              child: Text(solution.label),
            ),
            null => CupertinoButton.tinted(
              sizeStyle: CupertinoButtonSize.medium,
              onPressed: view.syncNow,
              child: Text(l10n.syncNowAction),
            ),
          },
        ),
        if (viewModel.phase == SyncPhase.identityChanged) ...[
          InfoCard(
            message: l10n.syncIdentityWarning,
            tone: InfoCardTone.warning,
            style: IosTheme.infoCardStyle(context),
          ),
          TitledListIos(
            title: l10n.syncIdentityCauses,
            children: [
              IconListTileIos(
                icon: CupertinoIcons.lock_shield,
                title: l10n.syncIdentityNewKey,
                subtitle: l10n.syncIdentityNewKeyText,
                subtitleLines: 3,
              ),
              IconListTileIos(
                icon: CupertinoIcons.eye,
                title: l10n.syncIdentityAttack,
                titleLines: 2,
                subtitle: l10n.syncIdentityAttackText,
                subtitleLines: 3,
              ),
            ],
          ),
        ],
        for (final warning in viewModel.warnings(l10n))
          InfoCard(
            message: warning,
            tone: InfoCardTone.warning,
            style: IosTheme.infoCardStyle(context),
          ),
        TitledListIos(
          title: l10n.syncServer,
          children: [
            IconListTileIos(
              icon: CupertinoIcons.tray_2,
              title: viewModel.status.host,
              subtitle: viewModel.serverText(l10n),
            ),
          ],
        ),
        if (viewModel.canSeeDevices || viewModel.conflictCount > 0)
          CupertinoListSection.insetGrouped(
            margin: EdgeInsets.zero,
            topMargin: 0,
            children: [
              if (viewModel.canSeeDevices)
                IconListTileIos(
                  icon: CupertinoIcons.device_laptop,
                  title: l10n.devicesTitle,
                  subtitle: viewModel.devicesText(l10n),
                  onTap: () => unawaited(context.push(Routes.syncDevices)),
                ),
              if (viewModel.conflictCount > 0)
                IconListTileIos(
                  icon: CupertinoIcons.arrow_branch,
                  title: l10n.conflictsTitle,
                  subtitle: viewModel.conflictsText(l10n),
                  onTap: () => unawaited(context.push(Routes.conflicts)),
                ),
            ],
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            TitledListIos(
              title: l10n.syncAddDevice,
              children: [
                IconListTileIos(
                  icon: CupertinoIcons.number,
                  title: l10n.syncVaultId,
                  subtitle: viewModel.shownVaultId,
                  trailing: CupertinoButton(
                    padding: const EdgeInsetsDirectional.only(start: 12),
                    minimumSize: const Size.square(44),
                    onPressed: view.copyVaultId,
                    child: Icon(
                      viewModel.copied
                          ? CupertinoIcons.check_mark
                          : CupertinoIcons.doc_on_doc,
                      size: 22,
                      semanticLabel: l10n.syncVaultIdCopy,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: SectionCaptionIos(l10n.syncAddDeviceText),
            ),
          ],
        ),
        CupertinoListSection.insetGrouped(
          margin: EdgeInsets.zero,
          topMargin: 0,
          children: [
            IconListTileIos(
              icon: CupertinoIcons.xmark_circle,
              title: l10n.syncTurnOff,
              subtitle: l10n.syncTurnOffRow,
              trailing: view.turnOff == null
                  ? const CupertinoActivityIndicator()
                  : null,
              onTap: view.turnOff,
            ),
          ],
        ),
      ],
    );
  }
}
