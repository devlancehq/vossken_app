import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../domain/models/biometric/biometric_gate.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/biometric_icon.dart';
import '../../../core/ui/brand_footer.dart';
import '../../../core/ui/centered_scroll_view.dart';
import '../../../core/ui/info_card.dart';
import '../../../core/ui/ios/action_button_ios.dart';
import '../../../core/ui/ios/error_dialog_ios.dart';
import '../../../core/ui/ios/field_section_ios.dart';
import '../../../core/ui/ios/password_field_ios.dart';
import '../../../core/ui/ios/secret_key_field_ios.dart';
import '../../../core/ui/vossken_logo.dart';
import '../../view_models/unlock_viewmodel.dart';
import '../unlock_form.dart';

class UnlockScreenIos extends StatelessWidget {
  const UnlockScreenIos({super.key, required this.viewModel});

  final UnlockViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final text = CupertinoTheme.of(context).textTheme;
    final label = CupertinoColors.label.resolveFrom(context);
    final l10n = context.l10n;

    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      child: SafeArea(
        child: UnlockForm(
          viewModel: viewModel,
          onError: showErrorIos,
          builder: (context, form) => CenteredScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: VosskenLogo(height: 88)),
                const SizedBox(height: 40),
                Text(
                  l10n.unlockTitle,
                  textAlign: TextAlign.center,
                  style: text.title1,
                ),
                const SizedBox(height: 16),
                Text(
                  form.subtitle,
                  textAlign: TextAlign.center,
                  style: text.textStyle.copyWith(
                    color: IosTheme.supportingText.resolveFrom(context),
                  ),
                ),
                const SizedBox(height: 40),
                if (form.notice case final notice?) ...[
                  InfoCard(
                    message: notice,
                    tone: viewModel.biometricReason == BiometricReason.changed
                        ? InfoCardTone.warning
                        : InfoCardTone.info,
                    style: IosTheme.infoCardStyle(context),
                  ),
                  const SizedBox(height: 16),
                ],
                if (form.passwordNotice case final notice?) ...[
                  InfoCard(
                    message: notice,
                    style: IosTheme.infoCardStyle(context),
                  ),
                  const SizedBox(height: 16),
                ],
                if (viewModel.needsSecretKey) ...[
                  InfoCard(
                    message: l10n.unlockSecretKeyNote,
                    style: IosTheme.infoCardStyle(context),
                  ),
                  const SizedBox(height: 16),
                ],
                FieldSectionIos(
                  key: const ValueKey('password'),
                  label: l10n.createVaultPasswordLabel,
                  error: form.passwordError,
                  child: PasswordFieldIos(
                    label: l10n.createVaultPasswordLabel,
                    focusNode: form.passwordFocus,
                    obscured: viewModel.obscurePassword,
                    onToggleObscured: viewModel.toggleObscurePassword,
                    onChanged: viewModel.setPassword,
                    textInputAction: viewModel.needsSecretKey
                        ? TextInputAction.next
                        : TextInputAction.done,
                    onEditingComplete: viewModel.needsSecretKey
                        ? form.secretKeyFocus.requestFocus
                        : form.unlock,
                  ),
                ),
                if (viewModel.needsSecretKey) ...[
                  const SizedBox(height: 16),
                  FieldSectionIos(
                    key: const ValueKey('secretKey'),
                    label: l10n.emergencyKitSecretKey,
                    error: switch (viewModel.problem) {
                      UnlockProblem.wrongPasswordOrSecretKey =>
                        l10n.unlockWrongSecretKey,
                      UnlockProblem.invalidSecretKey =>
                        l10n.unlockInvalidSecretKey,
                      _ => null,
                    },
                    child: SecretKeyFieldIos(
                      label: l10n.emergencyKitSecretKey,
                      focusNode: form.secretKeyFocus,
                      onChanged: viewModel.setSecretKey,
                      onEditingComplete: form.unlock,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                ActionButtonIos(
                  label: l10n.unlockAction,
                  icon: CupertinoIcons.lock_open,
                  busy: viewModel.unlock.running,
                  onPressed: form.canUnlock ? form.unlock : null,
                ),
                if (viewModel.canUseBiometrics) ...[
                  const SizedBox(height: 16),
                  ActionButtonIos.secondary(
                    label: l10n.unlockBiometricAction(
                      viewModel.biometricKind.name,
                    ),
                    icon: biometricIcon(viewModel.biometricKind),
                    onPressed: form.unlockWithBiometrics,
                  ),
                ],
                const SizedBox(height: 40),
                BrandFooter(
                  style: text.footnote.copyWith(
                    fontWeight: FontWeight.w600,
                    color: CupertinoColors.secondaryLabel.resolveFrom(context),
                  ),
                  nameColor: label,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
