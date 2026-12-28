import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/password_strength/password_strength.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/themes/android_theme.dart';
import '../../../core/ui/android/biometric_icon_android.dart';
import '../../../core/ui/android/error_snack_bar_android.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../../core/ui/android/visibility_button_android.dart';
import '../../../core/ui/password_strength_meter.dart';
import '../../view_models/password_change_viewmodel.dart';
import '../password_change_form.dart';

class PasswordChangeScreenAndroid extends StatelessWidget {
  const PasswordChangeScreenAndroid({super.key, required this.viewModel});

  final PasswordChangeViewModel viewModel;

  @override
  Widget build(BuildContext context) => PasswordChangeForm(
    viewModel: viewModel,
    onError: showErrorAndroid,
    builder: (context, form) {
      final l10n = context.l10n;
      final viewModel = form.viewModel;
      final primary = Theme.of(context).colorScheme.primary;
      return Scaffold(
        appBar: AppBar(title: Text(l10n.passwordChangeTitle)),
        body: AbsorbPointer(
          absorbing: form.isBusy,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _PasswordField(
                  label: l10n.passwordChangeCurrent,
                  focusNode: form.currentFocus,
                  autofocus: true,
                  obscured: viewModel.obscureCurrent,
                  onToggleObscured: viewModel.toggleObscureCurrent,
                  onChanged: viewModel.setCurrent,
                  onEditingComplete: form.nextFocus.requestFocus,
                  error: form.currentError,
                ),
                const SizedBox(height: 16),
                _PasswordField(
                  label: l10n.passwordChangeNew,
                  focusNode: form.nextFocus,
                  obscured: viewModel.obscureNext,
                  onToggleObscured: viewModel.toggleObscureNext,
                  onChanged: viewModel.setNext,
                  onEditingComplete: form.repeatFocus.requestFocus,
                  error: form.nextError,
                ),
                if (viewModel.strength != PasswordStrength.none &&
                    form.nextError == null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: PasswordStrengthMeter(
                      strength: viewModel.strength,
                      style: AndroidTheme.strengthMeterStyle(context),
                    ),
                  ),
                const SizedBox(height: 16),
                _PasswordField(
                  key: const ValueKey('repeat'),
                  label: l10n.passwordChangeRepeat,
                  focusNode: form.repeatFocus,
                  obscured: viewModel.obscureRepeat,
                  onToggleObscured: viewModel.toggleObscureRepeat,
                  onChanged: viewModel.setRepeat,
                  textInputAction: TextInputAction.done,
                  onEditingComplete: form.submitFromKeyboard,
                  error: form.repeatError,
                ),
                GroupedListHeader(l10n.passwordChangeNextTitle),
                GroupedList(
                  children: [
                    ListTile(
                      leading: Icon(
                        Icons.inventory_2_outlined,
                        color: primary,
                      ),
                      title: Text(l10n.passwordChangeItems),
                      subtitle: Text(l10n.passwordChangeItemsText),
                    ),
                    ListTile(
                      leading: Icon(Icons.history, color: primary),
                      title: Text(l10n.passwordChangeBackups),
                      subtitle: Text(l10n.passwordChangeBackupsText),
                    ),
                    if (viewModel.turnsOffBiometrics)
                      ListTile(
                        leading: Icon(
                          biometricIconAndroid(viewModel.biometricKind),
                          color: primary,
                        ),
                        title: Text(
                          l10n.passwordChangeBiometrics(
                            viewModel.biometricKind.name,
                          ),
                        ),
                        subtitle: Text(l10n.passwordChangeBiometricsText),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        // The scaffold leaves this bar behind the keyboard.
        bottomNavigationBar: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: BottomAppBar(
            height: 80,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: FilledButton(
              style: AndroidTheme.largeButton(context),
              onPressed: form.submit,
              child: form.isBusy
                  ? const SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(strokeWidth: 3),
                    )
                  : Text(l10n.passwordChangeAction),
            ),
          ),
        ),
      );
    },
  );
}

class _PasswordField extends StatelessWidget {
  const _PasswordField({
    super.key,
    required this.label,
    required this.focusNode,
    required this.obscured,
    required this.onToggleObscured,
    required this.onChanged,
    required this.onEditingComplete,
    required this.error,
    this.autofocus = false,
    this.textInputAction = TextInputAction.next,
  });

  final String label;
  final FocusNode focusNode;
  final bool obscured;
  final VoidCallback onToggleObscured;
  final ValueChanged<String> onChanged;

  /// The default would focus the visibility button first.
  final VoidCallback onEditingComplete;
  final String? error;
  final bool autofocus;
  final TextInputAction textInputAction;

  @override
  Widget build(BuildContext context) => TextField(
    focusNode: focusNode,
    autofocus: autofocus,
    obscureText: obscured,
    enableSuggestions: false,
    autocorrect: false,
    textInputAction: textInputAction,
    onChanged: onChanged,
    onEditingComplete: onEditingComplete,
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: const Icon(Icons.lock_outline),
      errorText: error,
      errorMaxLines: 3,
      suffixIcon: VisibilityButtonAndroid(
        obscured: obscured,
        onPressed: onToggleObscured,
      ),
    ),
  );
}
