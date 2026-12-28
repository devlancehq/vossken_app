import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

/// Borderless text field for a grouped row, with an optional icon.
class TextFieldIos extends StatelessWidget {
  const TextFieldIos({
    super.key,
    required this.label,
    this.icon,
    this.placeholder,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.isProse = true,
    this.keyboardType,
    this.inputFormatters,
    this.scrollPadding = const EdgeInsets.all(20),
    this.textCapitalization = TextCapitalization.none,
    this.minLines = 1,
    this.maxLines = 1,
    this.textInputAction,
    required this.onChanged,
    this.onEditingComplete,
  });

  /// For screen readers. The visible label is above the row.
  final String label;
  final IconData? icon;
  final String? placeholder;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool autofocus;

  /// Allows suggestions and corrections.
  final bool isProse;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  /// Kept free around the caret above the keyboard.
  final EdgeInsets scrollPadding;
  final TextCapitalization textCapitalization;
  final int minLines;
  final int maxLines;
  final TextInputAction? textInputAction;
  final ValueChanged<String> onChanged;
  final VoidCallback? onEditingComplete;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        label: label,
        child: CupertinoTextField.borderless(
          controller: controller,
          focusNode: focusNode,
          autofocus: autofocus,
          placeholder: placeholder,
          enableSuggestions: isProse,
          autocorrect: isProse,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          scrollPadding: scrollPadding,
          textCapitalization: textCapitalization,
          minLines: minLines,
          maxLines: maxLines,
          textInputAction: textInputAction,
          onChanged: onChanged,
          onEditingComplete: onEditingComplete,
          padding: EdgeInsetsDirectional.fromSTEB(
            icon == null ? 16 : 0,
            12,
            16,
            12,
          ),
          crossAxisAlignment: maxLines == 1
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          prefix: icon == null
              ? null
              : Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    16,
                    maxLines == 1 ? 0 : 13,
                    12,
                    0,
                  ),
                  child: Icon(
                    icon,
                    size: 20,
                    color: CupertinoColors.secondaryLabel.resolveFrom(context),
                  ),
                ),
        ),
      ),
    );
  }
}
