import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../masked_text_controller.dart';
import 'visibility_button_ios.dart';

/// Borderless field for a secret in a [CupertinoListSection] row, with an icon
/// and a button that shows or hides the text.
class PasswordFieldIos extends StatelessWidget {
  const PasswordFieldIos({
    super.key,
    required this.label,
    required this.obscured,
    required this.onToggleObscured,
    required this.onChanged,
    this.secretName,
    this.icon = CupertinoIcons.lock,
    this.placeholder,
    this.maxLines = 1,
    this.controller,
    this.keyboardType,
    this.inputFormatters,
    this.focusNode,
    this.autofocus = false,
    this.textInputAction,
    this.onEditingComplete,
    this.action,
  });

  /// For screen readers. The visible label is above the row.
  final String label;
  final bool obscured;
  final VoidCallback onToggleObscured;
  final ValueChanged<String> onChanged;

  /// Names the secret in the button's label. See [VisibilityButtonIos.label].
  final String? secretName;
  final IconData icon;
  final String? placeholder;

  /// With more than one, [controller] has to be a [MaskedTextController].
  final int maxLines;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final FocusNode? focusNode;
  final bool autofocus;
  final TextInputAction? textInputAction;
  final VoidCallback? onEditingComplete;

  /// A second button, [actionWidth] wide.
  final Widget? action;

  static const actionWidth = 48.0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: AlignmentDirectional.topEnd,
      children: [
        MergeSemantics(
          child: Semantics(
            label: label,
            child: CupertinoTextField.borderless(
              controller: controller,
              keyboardType: keyboardType,
              inputFormatters: inputFormatters,
              focusNode: focusNode,
              autofocus: autofocus,
              placeholder: placeholder,
              minLines: 1,
              maxLines: maxLines,
              obscureText: obscured && maxLines == 1,
              smartDashesType: SmartDashesType.disabled,
              smartQuotesType: SmartQuotesType.disabled,
              crossAxisAlignment: CrossAxisAlignment.start,
              enableSuggestions: false,
              autocorrect: false,
              textInputAction: textInputAction,
              onChanged: onChanged,
              onEditingComplete: onEditingComplete,
              padding: const EdgeInsets.symmetric(vertical: 12),
              prefix: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 13, 12, 0),
                child: Icon(
                  icon,
                  size: 20,
                  color: CupertinoColors.secondaryLabel.resolveFrom(context),
                ),
              ),
              // Leaves room for the buttons.
              suffix: SizedBox(width: action == null ? 48 : 48 + actionWidth),
            ),
          ),
        ),
        // Outside the field, so it stays a control of its own for screen
        // readers.
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            VisibilityButtonIos(
              label: secretName,
              obscured: obscured,
              onPressed: onToggleObscured,
            ),
            ?action,
          ],
        ),
      ],
    );
  }
}
