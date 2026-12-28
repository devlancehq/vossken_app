import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/ui/desktop/back_button_desktop.dart';
import '../../../core/ui/desktop/dialog_desktop.dart';
import '../../../core/ui/desktop/error_toast_desktop.dart';
import '../../../core/ui/desktop/grouped_list_desktop.dart';
import '../../../core/ui/desktop/password_dialog_desktop.dart';
import '../../../core/ui/desktop/secret_key_card_desktop.dart';
import '../../view_models/secret_key_viewmodel.dart';
import '../secret_key_view.dart';

/// Takes the place of the settings next to the sidebar.
class SecretKeyScreenDesktop extends StatelessWidget {
  const SecretKeyScreenDesktop({super.key, required this.viewModel});

  final SecretKeyViewModel viewModel;

  static Future<Exception?> _confirm(
    BuildContext context,
    SecretKeyViewModel viewModel,
  ) => showDialogDesktop<Exception>(
    context: context,
    barrierLabel: context.l10n.cancelAction,
    builder: (context) => SecretKeyConfirmForm(
      viewModel: viewModel,
      builder: (context, form) => PasswordDialogDesktop(form: form),
    ),
  );

  @override
  Widget build(BuildContext context) => SecretKeyView(
    viewModel: viewModel,
    confirm: _confirm,
    onError: showErrorDesktop,
    builder: (context, view) {
      final theme = ShadTheme.of(context);
      final colors = theme.colorScheme;
      final l10n = context.l10n;
      final viewModel = view.viewModel;
      final isShown = viewModel.isShown;
      return SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 18,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: BackButtonDesktop(
                    label: l10n.settingsTitle,
                    onPressed: () => context.go(Routes.settings),
                  ),
                ),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.emergencyKitSecretKey,
                    style: theme.textTheme.h3.copyWith(
                      fontSize: 28,
                      height: 36 / 28,
                      color: colors.foreground,
                    ),
                  ),
                ),
                Text(
                  isShown
                      ? l10n.secretKeyShownLead
                      : l10n.secretKeyLeadDesktop,
                  style: theme.textTheme.muted,
                ),
                if (isShown) ...[
                  SecretKeyCardDesktop(
                    secretKey: viewModel.visibleSecretKey,
                    isCaptured: viewModel.isCaptured,
                    copied: viewModel.copied,
                    onCopy: view.copy,
                    onSavePdf: view.savePdf,
                  ),
                  Text(
                    l10n.secretKeyHides(
                      SecretKeyViewModel.shownFor.inSeconds,
                    ),
                    style: theme.textTheme.muted,
                  ),
                ] else ...[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.card,
                      border: Border.all(color: colors.border),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: GroupedRowDesktop(
                      icon: LucideIcons.keyRound,
                      title: l10n.secretKeySavedDesktop,
                      details: l10n.secretKeyStoreMacos,
                    ),
                  ),
                  ShadAlert(
                    icon: const Icon(LucideIcons.fileText),
                    description: Text(l10n.secretKeyKitDesktop),
                  ),
                ],
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: isShown
                      ? ShadButton.outline(
                          leading: const Icon(LucideIcons.eyeOff, size: 16),
                          onPressed: viewModel.hide,
                          child: Flexible(
                            child: Text(
                              l10n.secretKeyHide,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                      : ShadButton(
                          leading: const Icon(LucideIcons.eye, size: 16),
                          onPressed: view.show,
                          child: Flexible(
                            child: Text(
                              l10n.secretKeyShow,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
