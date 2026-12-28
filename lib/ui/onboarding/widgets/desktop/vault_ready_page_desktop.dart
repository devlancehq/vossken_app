import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/biometric_text.dart';
import '../../../core/themes/colors.dart';
import '../../../core/ui/biometric_icon.dart';
import '../../../core/ui/desktop/centered_page_desktop.dart';
import '../../../core/ui/desktop/error_toast_desktop.dart';
import '../../../core/ui/desktop/grouped_list_desktop.dart';
import '../../../settings/view_models/settings_viewmodel.dart';
import '../../../settings/widgets/desktop/biometric_enable_dialog_desktop.dart';
import '../../../settings/widgets/settings_view.dart';
import '../vault_ready_step.dart';

/// Says that a restored or joined vault is ready to use.
class VaultReadyPageDesktop extends StatelessWidget {
  const VaultReadyPageDesktop({
    super.key,
    required this.title,
    required this.steps,
    this.warning,
    this.nextTitle,
    required this.nextChildren,
    required this.viewModel,
  });

  final String title;
  final List<VaultReadyStep> steps;
  final String? warning;

  /// The title of the list with [nextChildren] and the biometric unlock.
  final String? nextTitle;
  final List<Widget> nextChildren;
  final SettingsViewModel viewModel;

  Future<void> _changeBiometrics(BuildContext context, bool isOn) async {
    if (!isOn) return viewModel.turnOffBiometrics.execute();
    final error = await showBiometricEnableDialogDesktop(
      context,
      viewModel.biometricKind,
    );
    if (error != null && context.mounted) showErrorDesktop(context, error);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final vossken = context.vossken;
    final l10n = context.l10n;
    Widget row(VaultReadyStep step) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        spacing: 14,
        children: [
          Icon(
            step.isComplete
                ? LucideIcons.circleCheck
                : LucideIcons.triangleAlert,
            size: 16,
            color: step.isComplete ? vossken.success : vossken.warning,
          ),
          Expanded(child: Text(step.text, style: theme.textTheme.small)),
        ],
      ),
    );
    return SettingsView(
      viewModel: viewModel,
      onError: showErrorDesktop,
      builder: (context) => CenteredPageDesktop(
        children: [
          Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              title,
              style: theme.textTheme.h2.copyWith(
                color: theme.colorScheme.foreground,
              ),
            ),
          ),
          GroupedListDesktop(
            children: [
              for (final step in steps) row(step),
            ],
          ),
          if (warning case final warning?)
            ShadAlert(
              icon: const Icon(LucideIcons.triangleAlert),
              iconColor: vossken.warning,
              decoration: ShadDecoration(
                border: ShadBorder.all(color: vossken.warningFill),
              ),
              descriptionStyle: theme.textTheme.muted.copyWith(
                color: vossken.onWarningContainer,
              ),
              description: Text(warning),
            ),
          GroupedListDesktop(
            title: nextTitle,
            children: [
              ...nextChildren,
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
                      ? (isOn) => unawaited(_changeBiometrics(context, isOn))
                      : null,
                ),
            ],
          ),
          ShadButton(
            onPressed: () => context.go(Routes.vault),
            child: Text(l10n.vaultRestoredAction),
          ),
        ],
      ),
    );
  }
}
