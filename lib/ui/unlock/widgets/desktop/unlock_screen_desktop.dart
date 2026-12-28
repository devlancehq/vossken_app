import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show CircularProgressIndicator;
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/biometric/biometric_gate.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/themes/colors.dart';
import '../../../core/ui/biometric_icon.dart';
import '../../../core/ui/desktop/centered_page_desktop.dart';
import '../../../core/ui/desktop/error_toast_desktop.dart';
import '../../../core/ui/desktop/password_field_desktop.dart';
import '../../../core/ui/desktop/secret_key_field_desktop.dart';
import '../../../core/ui/vossken_logo.dart';
import '../../view_models/unlock_viewmodel.dart';
import '../unlock_form.dart';

class UnlockScreenDesktop extends StatelessWidget {
  const UnlockScreenDesktop({super.key, required this.viewModel});

  final UnlockViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final vossken = context.vossken;
    final l10n = context.l10n;

    return UnlockForm(
      viewModel: viewModel,
      onError: showErrorDesktop,
      builder: (context, form) {
        final secretKeyError = switch (viewModel.problem) {
          UnlockProblem.wrongPasswordOrSecretKey => l10n.unlockWrongSecretKey,
          UnlockProblem.invalidSecretKey => l10n.unlockInvalidSecretKey,
          _ => null,
        };
        final isChanged = viewModel.biometricReason == BiometricReason.changed;
        return CenteredPageDesktop(
          spacing: 16,
          children: [
            const Center(child: VosskenLogo(height: 72)),
            Semantics(
              header: true,
              child: Text(
                l10n.unlockTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.h2.copyWith(color: colors.foreground),
              ),
            ),
            Text(
              form.subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.p.copyWith(
                height: 24 / 16,
                color: colors.mutedForeground,
              ),
            ),
            if (form.notice case final notice?)
              ShadAlert(
                icon: Icon(
                  isChanged ? LucideIcons.triangleAlert : LucideIcons.info,
                ),
                iconColor: isChanged ? vossken.warning : null,
                decoration: isChanged
                    ? ShadDecoration(
                        border: ShadBorder.all(color: vossken.warningFill),
                      )
                    : null,
                descriptionStyle: isChanged
                    ? theme.textTheme.muted.copyWith(
                        color: vossken.onWarningContainer,
                      )
                    : null,
                description: Text(notice),
              ),
            if (form.passwordNotice case final notice?)
              ShadAlert(
                icon: const Icon(LucideIcons.info),
                description: Text(notice),
              ),
            if (viewModel.needsSecretKey)
              ShadAlert(
                icon: const Icon(LucideIcons.keyRound),
                description: Text(l10n.unlockSecretKeyNote),
              ),
            PasswordFieldDesktop(
              key: const ValueKey('password'),
              label: l10n.createVaultPasswordLabel,
              focusNode: form.passwordFocus,
              obscured: viewModel.obscurePassword,
              textInputAction: viewModel.needsSecretKey
                  ? TextInputAction.next
                  : TextInputAction.done,
              onChanged: viewModel.setPassword,
              // The default would focus the button that shows the password.
              onEditingComplete: viewModel.needsSecretKey
                  ? form.secretKeyFocus.requestFocus
                  : form.unlock,
              onToggleObscured: viewModel.toggleObscurePassword,
              error: form.passwordError,
            ),
            if (viewModel.needsSecretKey)
              SecretKeyFieldDesktop(
                key: const ValueKey('secretKey'),
                label: l10n.emergencyKitSecretKey,
                focusNode: form.secretKeyFocus,
                onChanged: viewModel.setSecretKey,
                onEditingComplete: form.unlock,
                error: secretKeyError,
              ),
            ShadButton(
              enabled: form.canUnlock,
              onPressed: form.canUnlock ? form.unlock : null,
              leading: viewModel.unlock.running
                  ? SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.primaryForeground,
                      ),
                    )
                  : null,
              trailing: viewModel.unlock.running
                  ? null
                  : const Icon(LucideIcons.cornerDownLeft, size: 12),
              child: Text(l10n.unlockAction),
            ),
            if (viewModel.canUseBiometrics)
              ShadButton.outline(
                enabled: form.unlockWithBiometrics != null,
                onPressed: form.unlockWithBiometrics,
                leading: Icon(
                  biometricIcon(viewModel.biometricKind),
                  size: 16,
                ),
                child: Flexible(
                  child: Text(
                    l10n.unlockBiometricAction(viewModel.biometricKind.name),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
