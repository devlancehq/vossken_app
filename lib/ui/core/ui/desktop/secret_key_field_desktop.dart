import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../themes/fonts.dart';
import 'labeled_field_desktop.dart';

/// Input for a Secret Key with its label above.
class SecretKeyFieldDesktop extends StatelessWidget {
  const SecretKeyFieldDesktop({
    super.key,
    required this.label,
    this.controller,
    this.focusNode,
    required this.onChanged,
    this.onEditingComplete,
    this.textInputAction = TextInputAction.done,
    this.help,
    this.error,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback? onEditingComplete;
  final TextInputAction textInputAction;

  /// Shown below while there is no [error].
  final String? help;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return LabeledFieldDesktop(
      label: label,
      help: help,
      error: error,
      child: MergeSemantics(
        child: Semantics(
          label: label,
          child: ShadInput(
            controller: controller,
            focusNode: focusNode,
            enableSuggestions: false,
            autocorrect: false,
            textInputAction: textInputAction,
            onChanged: onChanged,
            onEditingComplete: onEditingComplete,
            style: theme.textTheme.muted.copyWith(
              fontFamily: VosskenFonts.mono,
              color: theme.colorScheme.foreground,
            ),
            decoration: ShadDecoration(hasError: error != null),
          ),
        ),
      ),
    );
  }
}
