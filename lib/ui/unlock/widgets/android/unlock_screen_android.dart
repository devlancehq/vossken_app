import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/biometric/biometric_gate.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/themes/android_theme.dart';
import '../../../core/ui/android/biometric_icon_android.dart';
import '../../../core/ui/android/error_snack_bar_android.dart';
import '../../../core/ui/android/field_error_android.dart';
import '../../../core/ui/android/secret_key_field_android.dart';
import '../../../core/ui/android/visibility_button_android.dart';
import '../../../core/ui/brand_footer.dart';
import '../../../core/ui/centered_scroll_view.dart';
import '../../../core/ui/info_card.dart';
import '../../../core/ui/vossken_logo.dart';
import '../../view_models/unlock_viewmodel.dart';
import '../unlock_form.dart';

class UnlockScreenAndroid extends StatelessWidget {
  const UnlockScreenAndroid({super.key, required this.viewModel});

  final UnlockViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;
    final l10n = context.l10n;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: theme.brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          child: UnlockForm(
            viewModel: viewModel,
            onError: showErrorAndroid,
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
                    style: text.headlineMedium?.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    form.subtitle,
                    textAlign: TextAlign.center,
                    style: text.bodyLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 40),
                  if (form.notice case final notice?) ...[
                    InfoCard(
                      message: notice,
                      tone:
                          viewModel.biometricReason == BiometricReason.changed
                          ? InfoCardTone.warning
                          : InfoCardTone.info,
                      style: AndroidTheme.infoCardStyle(context),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (form.passwordNotice case final notice?) ...[
                    InfoCard(
                      message: notice,
                      style: AndroidTheme.infoCardStyle(context),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (viewModel.needsSecretKey) ...[
                    InfoCard(
                      message: l10n.unlockSecretKeyNote,
                      style: AndroidTheme.infoCardStyle(context),
                    ),
                    const SizedBox(height: 16),
                  ],
                  TextField(
                    key: const ValueKey('password'),
                    focusNode: form.passwordFocus,
                    obscureText: viewModel.obscurePassword,
                    enableSuggestions: false,
                    autocorrect: false,
                    textInputAction: viewModel.needsSecretKey
                        ? TextInputAction.next
                        : TextInputAction.done,
                    onChanged: viewModel.setPassword,
                    // The default would focus the visibility button first.
                    onEditingComplete: viewModel.needsSecretKey
                        ? form.secretKeyFocus.requestFocus
                        : form.unlock,
                    decoration: InputDecoration(
                      labelText: l10n.createVaultPasswordLabel,
                      prefixIcon: const Icon(Icons.lock_outline),
                      error: switch (form.passwordError) {
                        final error? => FieldErrorAndroid(error),
                        null => null,
                      },
                      suffixIcon: VisibilityButtonAndroid(
                        obscured: viewModel.obscurePassword,
                        onPressed: viewModel.toggleObscurePassword,
                      ),
                    ),
                  ),
                  if (viewModel.needsSecretKey) ...[
                    const SizedBox(height: 16),
                    SecretKeyFieldAndroid(
                      key: const ValueKey('secretKey'),
                      label: l10n.emergencyKitSecretKey,
                      focusNode: form.secretKeyFocus,
                      onChanged: viewModel.setSecretKey,
                      onEditingComplete: form.unlock,
                      error: switch (viewModel.problem) {
                        UnlockProblem.wrongPasswordOrSecretKey =>
                          l10n.unlockWrongSecretKey,
                        UnlockProblem.invalidSecretKey =>
                          l10n.unlockInvalidSecretKey,
                        _ => null,
                      },
                    ),
                  ],
                  const SizedBox(height: 16),
                  FilledButton(
                    style: AndroidTheme.largeButton(context),
                    onPressed: form.canUnlock ? form.unlock : null,
                    child: viewModel.unlock.running
                        ? const SizedBox.square(
                            dimension: 24,
                            child: CircularProgressIndicator(strokeWidth: 3),
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 8,
                            children: [
                              const Icon(Icons.lock_open, size: 24),
                              Flexible(child: Text(l10n.unlockAction)),
                            ],
                          ),
                  ),
                  if (viewModel.canUseBiometrics) ...[
                    const SizedBox(height: 16),
                    OutlinedButton(
                      style: AndroidTheme.largeButton(context),
                      onPressed: form.unlockWithBiometrics,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 8,
                        children: [
                          Icon(
                            biometricIconAndroid(viewModel.biometricKind),
                            size: 24,
                          ),
                          Flexible(
                            child: Text(
                              l10n.unlockBiometricAction(
                                viewModel.biometricKind.name,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 40),
                  BrandFooter(
                    style: text.labelMedium!.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                    nameColor: colors.onSurface,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
