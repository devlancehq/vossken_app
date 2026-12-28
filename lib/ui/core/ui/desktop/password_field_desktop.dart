import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../masked_text_controller.dart';
import 'labeled_field_desktop.dart';

/// Input for a secret with its label above, a button that shows the text and
/// an optional error below.
class PasswordFieldDesktop extends StatelessWidget {
  const PasswordFieldDesktop({
    super.key,
    required this.label,
    required this.obscured,
    required this.onChanged,
    required this.onToggleObscured,
    this.secretName,
    this.placeholder,
    this.maxLines = 1,
    this.help,
    this.controller,
    this.keyboardType,
    this.inputFormatters,
    this.focusNode,
    this.autofocus = false,
    this.textInputAction,
    this.onEditingComplete,
    this.onSubmitted,
    this.error,
  });

  final String label;
  final bool obscured;
  final ValueChanged<String> onChanged;
  final VoidCallback onToggleObscured;

  /// Names the secret in the button's label. A password if null.
  final String? secretName;
  final String? placeholder;

  /// With more than one, [controller] has to be a [MaskedTextController].
  final int maxLines;

  /// Shown below while there is no error.
  final String? help;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final FocusNode? focusNode;
  final bool autofocus;
  final TextInputAction? textInputAction;
  final VoidCallback? onEditingComplete;
  final ValueChanged<String>? onSubmitted;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final l10n = context.l10n;
    final secret = secretName ?? l10n.secretPassword;
    final tooltip = obscured
        ? l10n.showSecret(secret)
        : l10n.hideSecret(secret);

    return LabeledFieldDesktop(
      label: label,
      error: error,
      help: help,
      child: Stack(
        alignment: maxLines == 1
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.topEnd,
        children: [
          MergeSemantics(
            child: Semantics(
              label: label,
              child: ShadInput(
                controller: controller,
                keyboardType: keyboardType,
                inputFormatters: inputFormatters,
                focusNode: focusNode,
                autofocus: autofocus,
                placeholder: placeholder == null ? null : Text(placeholder!),
                minLines: 1,
                maxLines: maxLines,
                obscureText: obscured && maxLines == 1,
                smartDashesType: SmartDashesType.disabled,
                smartQuotesType: SmartQuotesType.disabled,
                enableSuggestions: false,
                autocorrect: false,
                textInputAction: textInputAction,
                onChanged: onChanged,
                onEditingComplete: onEditingComplete,
                onSubmitted: onSubmitted,
                // Leaves room for the button.
                padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 42, 8),
                decoration: ShadDecoration(hasError: error != null),
              ),
            ),
          ),
          // Outside the input, so it stays a control of its own for screen
          // readers.
          PositionedDirectional(
            end: 10,
            // Centred on the first line.
            top: maxLines == 1 ? null : 8,
            child: ShadTooltip(
              builder: (context) => Text(tooltip),
              child: Semantics(
                label: tooltip,
                child: ShadIconButton.ghost(
                  width: 24,
                  height: 24,
                  padding: EdgeInsets.zero,
                  foregroundColor: colors.mutedForeground,
                  icon: Icon(
                    obscured ? LucideIcons.eye : LucideIcons.eyeOff,
                    size: 16,
                  ),
                  onPressed: onToggleObscured,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
