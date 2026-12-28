import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/sync/sync_phase.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/themes/android_theme.dart';
import '../../../core/themes/colors.dart';
import '../../../core/ui/android/bottom_button_android.dart';
import '../../../core/ui/android/error_snack_bar_android.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../../core/ui/android/state_card_android.dart';
import '../../../core/ui/android/titled_list_android.dart';
import '../../../core/ui/info_card.dart';
import '../../view_models/sync_viewmodel.dart';
import '../sync_text.dart';
import '../sync_view.dart';
import 'sync_password_dialog_android.dart';
import 'sync_turn_off_sheet_android.dart';

class SyncScreenAndroid extends StatelessWidget {
  const SyncScreenAndroid({super.key, required this.viewModel});

  final SyncViewModel viewModel;

  Future<void> _enterPin(BuildContext context) async {
    final isSaved = await context.push<bool>(Routes.serverPin);
    if (isSaved != true || !context.mounted) return;
    showMessageAndroid(context, context.l10n.syncResumed);
  }

  @override
  Widget build(BuildContext context) => SyncView(
    viewModel: viewModel,
    confirmTurnOff: showSyncTurnOffSheetAndroid,
    onError: showErrorAndroid,
    askPassword: showSyncPasswordDialogAndroid,
    enterPin: (context) => unawaited(_enterPin(context)),
    onMessage: showMessageAndroid,
    builder: (context, view) {
      final isOn = view.viewModel.isOn;
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.syncTitle)),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: isOn ? _On(view) : const _Off(),
        ),
        bottomNavigationBar: isOn
            ? null
            : BottomButtonAndroid(
                label: context.l10n.syncSetUpAction,
                onPressed: () => unawaited(context.push(Routes.setUpSync)),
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
    final colors = Theme.of(context).colorScheme;
    Widget row(IconData icon, String title, String text) => ListTile(
      leading: Icon(icon, color: colors.primary),
      title: Text(title),
      subtitle: Text(text),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StateCardAndroid(
          icon: Icons.cloud_off_outlined,
          background: colors.secondaryContainer,
          foreground: colors.onSecondaryContainer,
          title: l10n.syncOffTitle,
          text: l10n.syncOffText,
        ),
        TitledListAndroid(
          title: l10n.syncHow,
          children: [
            row(
              Icons.lock_outline,
              l10n.syncHowEncrypted,
              l10n.syncHowEncryptedText,
            ),
            row(
              Icons.devices_outlined,
              l10n.syncHowDevices,
              l10n.syncHowDevicesText,
            ),
            row(
              Icons.cloud_off_outlined,
              l10n.syncHowOff,
              l10n.syncHowOffText,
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final vossken = context.vossken;
    final viewModel = view.viewModel;
    final (icon, background, foreground) = switch (viewModel.mood) {
      SyncMood.good => (
        Icons.cloud_done_outlined,
        vossken.success.withValues(alpha: 0.12),
        vossken.success,
      ),
      SyncMood.busy => (
        Icons.cloud_sync_outlined,
        colors.secondaryContainer,
        colors.onSecondaryContainer,
      ),
      SyncMood.bad => (
        Icons.sync_problem,
        vossken.warningContainer,
        vossken.onWarningContainer,
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StateCardAndroid(
          icon: icon,
          background: background,
          foreground: foreground,
          title: viewModel.title(l10n),
          text: viewModel.details(context),
          action: switch (view.solution) {
            final solution? => FilledButton(
              onPressed: solution.onPressed,
              child: Text(solution.label),
            ),
            null => FilledButton.tonalIcon(
              onPressed: view.syncNow,
              icon: const Icon(Icons.sync),
              label: Text(l10n.syncNowAction),
            ),
          },
        ),
        if (viewModel.phase == SyncPhase.identityChanged) ...[
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: InfoCard(
              message: l10n.syncIdentityWarning,
              tone: InfoCardTone.warning,
              style: AndroidTheme.infoCardStyle(context),
            ),
          ),
          TitledListAndroid(
            title: l10n.syncIdentityCauses,
            children: [
              ListTile(
                leading: const GroupedListIcon(Icons.key_outlined),
                title: Text(l10n.syncIdentityNewKey),
                subtitle: Text(l10n.syncIdentityNewKeyText),
              ),
              ListTile(
                leading: const GroupedListIcon(Icons.visibility_outlined),
                title: Text(l10n.syncIdentityAttack),
                subtitle: Text(l10n.syncIdentityAttackText),
              ),
            ],
          ),
        ],
        for (final warning in viewModel.warnings(l10n))
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: InfoCard(
              message: warning,
              tone: InfoCardTone.warning,
              style: AndroidTheme.infoCardStyle(context),
            ),
          ),
        TitledListAndroid(
          title: l10n.syncServer,
          children: [
            ListTile(
              leading: const GroupedListIcon(Icons.dns_outlined),
              title: Text(viewModel.status.host),
              subtitle: Text(viewModel.serverText(l10n)),
            ),
          ],
        ),
        if (viewModel.canSeeDevices || viewModel.conflictCount > 0) ...[
          const SizedBox(height: 16),
          GroupedList(
            children: [
              if (viewModel.canSeeDevices)
                ListTile(
                  leading: const GroupedListIcon(Icons.devices_outlined),
                  title: Text(l10n.devicesTitle),
                  subtitle: Text(viewModel.devicesText(l10n)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => unawaited(context.push(Routes.syncDevices)),
                ),
              if (viewModel.conflictCount > 0)
                ListTile(
                  leading: const GroupedListIcon(Icons.call_split),
                  title: Text(l10n.conflictsTitle),
                  subtitle: Text(viewModel.conflictsText(l10n)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => unawaited(context.push(Routes.conflicts)),
                ),
            ],
          ),
        ],
        TitledListAndroid(
          title: l10n.syncAddDevice,
          children: [
            ListTile(
              leading: const GroupedListIcon(Icons.tag),
              title: Text(l10n.syncVaultId),
              subtitle: Text(viewModel.shownVaultId),
              trailing: IconButton(
                onPressed: view.copyVaultId,
                tooltip: l10n.syncVaultIdCopy,
                icon: Icon(
                  viewModel.copied ? Icons.check : Icons.content_copy,
                ),
              ),
              contentPadding: const EdgeInsetsDirectional.only(
                start: 16,
                end: 8,
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Text(
            l10n.syncAddDeviceText,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
        GroupedList(
          children: [
            ListTile(
              leading: const GroupedListIcon(Icons.cloud_off_outlined),
              title: Text(l10n.syncTurnOff),
              subtitle: Text(l10n.syncTurnOffRow),
              trailing: view.turnOff == null
                  ? const SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(strokeWidth: 3),
                    )
                  : const Icon(Icons.chevron_right),
              onTap: view.turnOff,
            ),
          ],
        ),
      ],
    );
  }
}

/// How sync is doing, at the top of the page.
