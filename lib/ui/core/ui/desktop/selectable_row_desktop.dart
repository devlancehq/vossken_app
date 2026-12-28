import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Row of a sidebar or list that can be selected and reached with Tab.
class SelectableRowDesktop extends StatelessWidget {
  const SelectableRowDesktop({
    super.key,
    this.selected = false,
    this.selectedColor,
    this.height = 32,
    this.padding = const EdgeInsets.symmetric(horizontal: 8),
    required this.onPressed,
    required this.child,
  });

  final bool selected;

  /// Defaults to [ShadColorScheme.accent].
  final Color? selectedColor;

  /// Grows with large text.
  final double height;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    return MergeSemantics(
      child: Semantics(
        selected: selected,
        child: ShadButton.ghost(
          height: MediaQuery.textScalerOf(context).scale(height),
          padding: padding,
          expands: true,
          backgroundColor: selected ? selectedColor ?? colors.accent : null,
          hoverBackgroundColor: selected ? selectedColor : null,
          foregroundColor: colors.foreground,
          hoverForegroundColor: colors.foreground,
          textStyle: theme.textTheme.small.copyWith(
            fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
          ),
          onPressed: onPressed,
          // Buttons centre their text.
          child: DefaultTextStyle.merge(
            textAlign: TextAlign.start,
            child: child,
          ),
        ),
      ),
    );
  }
}
