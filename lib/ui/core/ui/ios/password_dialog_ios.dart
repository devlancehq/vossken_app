import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../themes/ios_theme.dart';
import '../password_dialog_form.dart';
import 'visibility_button_ios.dart';

/// Asks for the master password.
class PasswordDialogIos extends StatelessWidget {
  const PasswordDialogIos({
    super.key,
    required this.form,
    this.isDestructive = false,
  });

  final PasswordDialogForm form;

  /// Whether the button deletes something.
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = form.error;
    return CupertinoAlertDialog(
      title: Text(form.title),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(form.text),
          const SizedBox(height: 16),
          Stack(
            alignment: AlignmentDirectional.centerEnd,
            children: [
              MergeSemantics(
                child: Semantics(
                  // The placeholder is read while the field is empty.
                  label: form.submit == null && !form.isBusy
                      ? null
                      : l10n.createVaultPasswordLabel,
                  child: CupertinoTextField(
                    focusNode: form.focus,
                    autofocus: true,
                    readOnly: form.isBusy,
                    placeholder: l10n.createVaultPasswordLabel,
                    // Leaves room for the button.
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      10,
                      11,
                      48,
                      11,
                    ),
                    obscureText: form.obscured,
                    enableSuggestions: false,
                    autocorrect: false,
                    textInputAction: TextInputAction.done,
                    onChanged: form.setPassword,
                    onEditingComplete: form.submitFromKeyboard,
                  ),
                ),
              ),
              // Outside the field, so it stays a control of its own for
              // screen readers.
              VisibilityButtonIos(
                obscured: form.obscured,
                onPressed: form.toggleObscured,
              ),
            ],
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  error,
                  textAlign: TextAlign.start,
                  style: CupertinoTheme.of(context).textTheme.footnote
                      .copyWith(
                        color: CupertinoColors.destructiveRed.resolveFrom(
                          context,
                        ),
                      ),
                ),
              ),
            ),
        ],
      ),
      actions: [
        CupertinoDialogAction(
          onPressed: form.cancel,
          child: Text(l10n.cancelAction),
        ),
        CupertinoDialogAction(
          isDefaultAction: !isDestructive,
          isDestructiveAction: isDestructive,
          onPressed: form.submit,
          child: form.isBusy
              ? const CupertinoActivityIndicator()
              : Text(form.action),
        ),
      ],
    );
  }
}
