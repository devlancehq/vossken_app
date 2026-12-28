import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show CircularProgressIndicator;
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/ui/desktop/back_button_desktop.dart';
import '../../../core/ui/desktop/centered_page_desktop.dart';
import '../../../core/ui/desktop/error_toast_desktop.dart';
import '../../../core/ui/desktop/grouped_list_desktop.dart';
import '../../../core/ui/desktop/password_field_desktop.dart';
import '../../../core/ui/desktop/secret_key_field_desktop.dart';
import '../../view_models/restore_vault_viewmodel.dart';
import '../restore_vault_form.dart';
import 'onboarding_header_desktop.dart';

class RestoreVaultScreenDesktop extends StatelessWidget {
  const RestoreVaultScreenDesktop({super.key, required this.viewModel});

  final RestoreVaultViewModel viewModel;

  @override
  Widget build(BuildContext context) => RestoreVaultForm(
    viewModel: viewModel,
    onError: showErrorDesktop,
    builder: (context, form) {
      final l10n = context.l10n;
      final viewModel = form.viewModel;
      final hasFile = viewModel.info != null;
      return ExcludeFocus(
        excluding: form.isRunning,
        child: AbsorbPointer(
          absorbing: form.isRunning,
          child: CenteredPageDesktop(
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: BackButtonDesktop(onPressed: context.pop),
              ),
              OnboardingHeaderDesktop(
                title: l10n.restoreVaultTitle,
                subtitle: l10n.restoreVaultSubtitleDesktop,
              ),
              GroupedListDesktop(
                children: [
                  if (hasFile)
                    GroupedRowDesktop(
                      icon: LucideIcons.fileText,
                      title: viewModel.fileName,
                      details: form.fileDetails,
                      trailing: ShadButton.outline(
                        enabled: form.pick != null,
                        onPressed: form.pick,
                        child: Text(l10n.backupImportChange),
                      ),
                    )
                  else
                    GroupedRowDesktop(
                      icon: LucideIcons.archiveRestore,
                      title: l10n.backupImportChoose,
                      details: l10n.backupImportChooseText,
                      trailing: const Icon(LucideIcons.chevronRight, size: 16),
                      onPressed: form.pick ?? () {},
                    ),
                ],
              ),
              if (form.fileError case final error?)
                Semantics(
                  liveRegion: true,
                  child: ShadAlert.destructive(
                    icon: const Icon(LucideIcons.circleAlert),
                    description: Text(error),
                  ),
                ),
              if (hasFile) ...[
                PasswordFieldDesktop(
                  key: const ValueKey('password'),
                  label: l10n.createVaultPasswordLabel,
                  controller: form.password,
                  focusNode: form.passwordFocus,
                  autofocus: true,
                  obscured: viewModel.obscurePassword,
                  textInputAction: TextInputAction.next,
                  onChanged: viewModel.setPassword,
                  // The default would focus the button that shows the
                  // password first.
                  onEditingComplete: form.secretKeyFocus.requestFocus,
                  onToggleObscured: viewModel.toggleObscurePassword,
                ),
                SecretKeyFieldDesktop(
                  key: const ValueKey('secretKey'),
                  label: l10n.emergencyKitSecretKey,
                  controller: form.secretKey,
                  focusNode: form.secretKeyFocus,
                  onChanged: viewModel.setSecretKey,
                  onEditingComplete: () => form.submit?.call(),
                  help: l10n.restoreVaultKeysHelp,
                  error: form.secretKeyError,
                ),
                ShadButton(
                  enabled: form.submit != null,
                  onPressed: form.submit,
                  leading: form.isRunning
                      ? SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: ShadTheme.of(
                              context,
                            ).colorScheme.primaryForeground,
                          ),
                        )
                      : null,
                  child: Text(l10n.restoreVaultAction),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}
