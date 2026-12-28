import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../password_dialog_form.dart';
import 'visibility_button_android.dart';

/// Asks for the master password.
class PasswordDialogAndroid extends StatelessWidget {
  const PasswordDialogAndroid({
    super.key,
    required this.form,
    this.isDestructive = false,
  });

  final PasswordDialogForm form;

  /// Whether the button deletes something.
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(form.title),
      scrollable: true,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            form.text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          // Includes room for the floating label.
          const SizedBox(height: 24),
          TextField(
            focusNode: form.focus,
            autofocus: true,
            readOnly: form.isBusy,
            obscureText: form.obscured,
            enableSuggestions: false,
            autocorrect: false,
            textInputAction: TextInputAction.done,
            onChanged: form.setPassword,
            onEditingComplete: form.submitFromKeyboard,
            decoration: InputDecoration(
              labelText: l10n.createVaultPasswordLabel,
              errorText: form.error,
              errorMaxLines: 4,
              suffixIcon: VisibilityButtonAndroid(
                obscured: form.obscured,
                onPressed: form.toggleObscured,
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: form.cancel, child: Text(l10n.cancelAction)),
        TextButton(
          style: isDestructive
              ? TextButton.styleFrom(foregroundColor: theme.colorScheme.error)
              : null,
          onPressed: form.submit,
          child: form.isBusy
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(form.action),
        ),
      ],
    );
  }
}
