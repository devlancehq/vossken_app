import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show CircularProgressIndicator;
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/password_strength/password_strength.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/themes/desktop_theme.dart';
import '../../../core/ui/desktop/dialog_desktop.dart';
import '../../../core/ui/desktop/error_toast_desktop.dart';
import '../../../core/ui/desktop/password_field_desktop.dart';
import '../../../core/ui/password_strength_meter.dart';
import '../../view_models/password_change_viewmodel.dart';
import '../password_change_form.dart';

/// Returns true once the password is changed.
Future<bool?> showPasswordChangeDialogDesktop(BuildContext context) {
  return showDialogDesktop<bool>(
    context: context,
    // A click beside the dialog would lose what was typed.
    barrierDismissible: false,
    barrierLabel: context.l10n.cancelAction,
    builder: (context) => ChangeNotifierProvider(
      create: (context) => PasswordChangeViewModel(
        passwordChangeUseCase: context.read(),
        autoLockRepository: context.read(),
        biometricRepository: context.read(),
      ),
      builder: (context, _) => PasswordChangeForm(
        viewModel: context.read(),
        onError: showErrorDesktop,
        builder: (context, form) {
          final l10n = context.l10n;
          final viewModel = form.viewModel;
          return ShadDialog(
            closeIcon: const SizedBox.shrink(),
            title: Text(l10n.passwordChangeTitle),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: [
                ExcludeFocus(
                  excluding: form.isBusy,
                  child: AbsorbPointer(
                    absorbing: form.isBusy,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 16,
                      children: [
                        PasswordFieldDesktop(
                          label: l10n.passwordChangeCurrent,
                          focusNode: form.currentFocus,
                          autofocus: true,
                          obscured: viewModel.obscureCurrent,
                          textInputAction: TextInputAction.next,
                          onChanged: viewModel.setCurrent,
                          onEditingComplete: form.nextFocus.requestFocus,
                          onToggleObscured: viewModel.toggleObscureCurrent,
                          error: form.currentError,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            PasswordFieldDesktop(
                              label: l10n.passwordChangeNew,
                              focusNode: form.nextFocus,
                              obscured: viewModel.obscureNext,
                              textInputAction: TextInputAction.next,
                              onChanged: viewModel.setNext,
                              onEditingComplete: form.repeatFocus.requestFocus,
                              onToggleObscured: viewModel.toggleObscureNext,
                              error: form.nextError,
                            ),
                            if (viewModel.strength != PasswordStrength.none &&
                                form.nextError == null)
                              Padding(
                                padding: const EdgeInsets.only(top: 14),
                                child: PasswordStrengthMeter(
                                  strength: viewModel.strength,
                                  style: DesktopTheme.strengthMeterStyle(
                                    context,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        PasswordFieldDesktop(
                          label: l10n.passwordChangeRepeat,
                          focusNode: form.repeatFocus,
                          obscured: viewModel.obscureRepeat,
                          textInputAction: TextInputAction.done,
                          onChanged: viewModel.setRepeat,
                          onEditingComplete: form.submitFromKeyboard,
                          onToggleObscured: viewModel.toggleObscureRepeat,
                          error: form.repeatError,
                        ),
                      ],
                    ),
                  ),
                ),
                ShadAlert(
                  icon: const Icon(LucideIcons.info),
                  description: Text(
                    viewModel.turnsOffBiometrics
                        ? l10n.passwordChangeNoteBiometricsDesktop(
                            viewModel.biometricKind.name,
                          )
                        : l10n.passwordChangeNoteDesktop,
                  ),
                ),
                OverflowBar(
                  alignment: MainAxisAlignment.end,
                  overflowAlignment: OverflowBarAlignment.end,
                  spacing: 8,
                  overflowSpacing: 8,
                  children: [
                    ShadButton.outline(
                      enabled: form.cancel != null,
                      onPressed: form.cancel,
                      child: Text(l10n.cancelAction),
                    ),
                    ShadButton(
                      enabled: form.submit != null,
                      leading: form.isBusy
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
                      onPressed: form.submit,
                      child: Flexible(
                        child: Text(
                          l10n.passwordChangeAction,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}
