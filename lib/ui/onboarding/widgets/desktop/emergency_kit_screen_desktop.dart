import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../../utils/result.dart';
import '../../../core/emergency_kit_pdf.dart';
import '../../../core/themes/colors.dart';
import '../../../core/ui/command_listener.dart';
import '../../../core/ui/desktop/centered_page_desktop.dart';
import '../../../core/ui/desktop/error_toast_desktop.dart';
import '../../../core/ui/desktop/secret_key_card_desktop.dart';
import '../../view_models/emergency_kit_viewmodel.dart';
import 'onboarding_header_desktop.dart';

class EmergencyKitScreenDesktop extends StatelessWidget {
  const EmergencyKitScreenDesktop({super.key, required this.viewModel});

  final EmergencyKitViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final vossken = context.vossken;
    final l10n = context.l10n;

    return ListenableBuilder(
      listenable: Listenable.merge([
        viewModel,
        viewModel.load,
        viewModel.savePdf,
      ]),
      builder: (context, _) => CommandListener(
        command: viewModel.copy,
        onError: showErrorDesktop,
        child: CommandListener(
          command: viewModel.savePdf,
          onError: showErrorDesktop,
          child: CenteredPageDesktop(
            children: [
              OnboardingHeaderDesktop(
                title: l10n.emergencyKitTitle,
                subtitle: l10n.emergencyKitSubtitleDesktop,
              ),
              SecretKeyCardDesktop(
                secretKey: viewModel.visibleSecretKey,
                isCaptured: viewModel.isCaptured,
                copied: viewModel.copied,
                error: switch (viewModel.load.result) {
                  Error(:final error) => error,
                  _ => null,
                },
                onRetry: viewModel.load.execute,
                onCopy: viewModel.hasSecretKey ? viewModel.copy.execute : null,
                onSavePdf: viewModel.hasSecretKey && !viewModel.savePdf.running
                    ? () => viewModel.savePdf.execute(emergencyKitPdf(l10n))
                    : null,
              ),
              ShadAlert(
                icon: const Icon(LucideIcons.triangleAlert),
                iconColor: vossken.warning,
                decoration: ShadDecoration(
                  border: ShadBorder.all(color: vossken.warningFill),
                ),
                descriptionStyle: theme.textTheme.muted.copyWith(
                  color: vossken.onWarningContainer,
                ),
                description: Text(l10n.emergencyKitWarningDesktop),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: MergeSemantics(
                    child: ShadCheckbox(
                      value: viewModel.savedConfirmed,
                      onChanged: viewModel.setSavedConfirmed,
                      icon: Icon(
                        LucideIcons.check,
                        size: 12,
                        color: theme.colorScheme.primaryForeground,
                      ),
                      label: Text(l10n.emergencyKitConfirm),
                    ),
                  ),
                ),
              ),
              Text(
                l10n.emergencyKitLaterHintDesktop,
                style: theme.textTheme.muted,
              ),
              ShadButton(
                enabled: viewModel.canContinue,
                onPressed: () => context.go(Routes.vault),
                child: Text(l10n.continueAction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
