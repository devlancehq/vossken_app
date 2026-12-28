import 'package:cupertino_ui/cupertino_ui.dart';

import '../../themes/fonts.dart';

/// Borderless input for a Secret Key in a [CupertinoListSection] row.
class SecretKeyFieldIos extends StatelessWidget {
  const SecretKeyFieldIos({
    super.key,
    required this.label,
    this.icon,
    this.controller,
    this.focusNode,
    required this.onChanged,
    this.onEditingComplete,
    this.textInputAction = TextInputAction.done,
  });

  /// For screen readers. The visible label is above the row.
  final String label;

  /// Lines the text up with fields that have one.
  final IconData? icon;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback? onEditingComplete;
  final TextInputAction textInputAction;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      label: label,
      child: CupertinoTextField.borderless(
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
        style: CupertinoTheme.of(
          context,
        ).textTheme.textStyle.copyWith(fontFamily: VosskenFonts.mono),
        padding: EdgeInsetsDirectional.fromSTEB(
          icon == null ? 16 : 0,
          12,
          16,
          12,
        ),
        prefix: icon == null
            ? null
            : Padding(
                padding: const EdgeInsetsDirectional.only(start: 16, end: 12),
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
