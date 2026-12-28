import 'package:material_ui/material_ui.dart';

import '../../themes/fonts.dart';
import 'field_error_android.dart';

/// Input for a Secret Key.
class SecretKeyFieldAndroid extends StatelessWidget {
  const SecretKeyFieldAndroid({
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
  Widget build(BuildContext context) => TextField(
    controller: controller,
    focusNode: focusNode,
    minLines: 1,
    maxLines: 2,
    keyboardType: TextInputType.visiblePassword,
    textCapitalization: TextCapitalization.characters,
    enableSuggestions: false,
    autocorrect: false,
    textInputAction: textInputAction,
    onChanged: onChanged,
    onEditingComplete: onEditingComplete,
    style: Theme.of(
      context,
    ).textTheme.bodyLarge?.copyWith(fontFamily: VosskenFonts.mono),
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: const Icon(Icons.key_outlined),
      helperText: help,
      helperMaxLines: 3,
      error: error == null ? null : FieldErrorAndroid(error!),
    ),
  );
}
