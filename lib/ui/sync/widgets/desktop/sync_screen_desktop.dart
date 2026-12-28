import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show CircularProgressIndicator;
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/sync/sync_phase.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/ui/desktop/error_toast_desktop.dart';
import '../../../core/ui/desktop/grouped_list_desktop.dart';
import '../../../core/ui/desktop/task_page_desktop.dart';
import '../../../core/ui/desktop/warning_alert_desktop.dart';
import '../../view_models/sync_viewmodel.dart';
import '../sync_text.dart';
import '../sync_view.dart';
import 'conflicts_dialog_desktop.dart';
import 'sync_password_dialog_desktop.dart';
import 'sync_turn_off_dialog_desktop.dart';

/// Takes the place of the settings next to the sidebar.
class SyncScreenDesktop extends StatelessWidget {
  const SyncScreenDesktop({super.key, required this.viewModel});

  final SyncViewModel viewModel;

  @override
  Widget build(BuildContext context) => SyncView(
    viewModel: viewModel,
    confirmTurnOff: showSyncTurnOffDialogDesktop,
    onError: showErrorDesktop,
    askPassword: showSyncPasswordDialogDesktop,
    enterPin: (context) => context.go(Routes.serverPin),
    onMessage: showMessageDesktop,
    builder: (context, view) => view.viewModel.isOn ? _On(view) : const _Off(),
  );
}

class _Off extends StatelessWidget {
  const _Off();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TaskPageDesktop(
      onBack: () => context.go(Routes.settings),
      title: l10n.syncOffTitle,
      text: l10n.syncOffTextDesktop,
      children: [
        GroupedListDesktop(
          children: [
            GroupedRowDesktop(
              icon: LucideIcons.lock,
              title: l10n.syncHowEncrypted,
              details: l10n.syncHowEncryptedText,
            ),
            GroupedRowDesktop(
              icon: LucideIcons.monitorSmartphone,
              title: l10n.syncHowDevices,
              details: l10n.syncHowDevicesText,
            ),
            GroupedRowDesktop(
              icon: LucideIcons.cloudOff,
              title: l10n.syncHowOff,
              details: l10n.syncHowOffText,
            ),
          ],
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ShadButton(
            leading: const Icon(LucideIcons.cloudUpload, size: 16),
            onPressed: () => context.go(Routes.setUpSync),
            child: Text(l10n.syncSetUpAction),
          ),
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
    final viewModel = view.viewModel;
    return TaskPageDesktop(
      onBack: () => context.go(Routes.settings),
      title: l10n.syncTitle,
      text: null,
      children: [
        GroupedListDesktop(
          children: [
            GroupedRowDesktop(
              icon: switch (viewModel.mood) {
                SyncMood.good => LucideIcons.cloudCheck,
                SyncMood.busy => LucideIcons.cloudUpload,
                SyncMood.bad => LucideIcons.cloudAlert,
              },
              title: viewModel.title(l10n),
              details: viewModel.details(context),
              trailing: switch (view.solution) {
                final solution? => ShadButton(
                  onPressed: solution.onPressed,
                  child: Text(solution.label),
                ),
                null => ShadButton.outline(
                  leading: const Icon(LucideIcons.refreshCw, size: 16),
                  enabled: view.syncNow != null,
                  onPressed: view.syncNow,
                  child: Text(l10n.syncNowAction),
                ),
              },
            ),
            GroupedRowDesktop(
              icon: LucideIcons.server,
              title: viewModel.status.host,
              details: viewModel.serverText(l10n),
            ),
            if (viewModel.canSeeDevices)
              GroupedRowDesktop(
                icon: LucideIcons.monitorSmartphone,
                title: l10n.devicesTitle,
                details: viewModel.devicesText(l10n),
                trailing: const Icon(LucideIcons.chevronRight, size: 16),
                onPressed: () => context.go(Routes.syncDevices),
              ),
            if (viewModel.conflictCount > 0)
              GroupedRowDesktop(
                icon: LucideIcons.gitFork,
                title: l10n.conflictsTitle,
                details: viewModel.conflictsText(l10n),
                trailing: const Icon(LucideIcons.chevronRight, size: 16),
                onPressed: () =>
                    unawaited(showConflictsDialogDesktop(context)),
              ),
          ],
        ),
        if (viewModel.phase == SyncPhase.identityChanged) ...[
          WarningAlertDesktop(l10n.syncIdentityWarning),
          GroupedListDesktop(
            title: l10n.syncIdentityCauses,
            children: [
              GroupedRowDesktop(
                icon: LucideIcons.keyRound,
                title: l10n.syncIdentityNewKey,
                details: l10n.syncIdentityNewKeyText,
              ),
              GroupedRowDesktop(
                icon: LucideIcons.eye,
                title: l10n.syncIdentityAttack,
                details: l10n.syncIdentityAttackText,
              ),
            ],
          ),
        ],
        for (final warning in viewModel.warnings(l10n))
          WarningAlertDesktop(warning),
        GroupedListDesktop(
          title: l10n.syncAddDevice,
          children: [
            GroupedRowDesktop(
              icon: LucideIcons.hash,
              title: l10n.syncVaultId,
              details: '${viewModel.shownVaultId}\n${l10n.syncAddDeviceText}',
              trailing: ShadButton.outline(
                leading: Icon(
                  viewModel.copied ? LucideIcons.check : LucideIcons.copy,
                  size: 16,
                ),
                onPressed: view.copyVaultId,
                child: Text(l10n.copyAction),
              ),
            ),
          ],
        ),
        GroupedListDesktop(
          children: [
            GroupedRowDesktop(
              icon: LucideIcons.cloudOff,
              title: l10n.syncTurnOff,
              isDestructive: true,
              trailing: view.turnOff == null
                  ? const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : null,
              onPressed: view.turnOff,
            ),
          ],
        ),
      ],
    );
  }
}
