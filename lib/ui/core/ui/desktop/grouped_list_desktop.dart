import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../themes/desktop_theme.dart';
import '../letters_or_icon.dart';

/// [GroupedRowDesktop]s in a card, with an optional title above and note below.
class GroupedListDesktop extends StatelessWidget {
  const GroupedListDesktop({
    super.key,
    this.title,
    required this.children,
    this.note,
  });

  final String? title;
  final List<Widget> children;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final title = this.title;
    final note = this.note;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        if (title != null)
          Semantics(
            header: true,
            child: Text(
              title,
              style: DesktopTheme.captionStyle(
                context,
              ).copyWith(fontWeight: FontWeight.w500),
            ),
          ),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: colors.card,
            border: Border.all(color: colors.border),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              for (final (index, child) in children.indexed) ...[
                if (index > 0) Container(height: 1, color: colors.border),
                child,
              ],
            ],
          ),
        ),
        if (note != null)
          Text(note, style: DesktopTheme.captionStyle(context)),
      ],
    );
  }
}

class GroupedRowDesktop extends StatelessWidget {
  const GroupedRowDesktop({
    super.key,
    required this.icon,
    this.letters,
    required this.title,
    this.details,
    this.trailing,
    this.isDestructive = false,
    this.onPressed,
  }) : value = null,
       onChanged = null;

  /// A row with a switch. It can't be changed without [onChanged].
  const GroupedRowDesktop.toggle({
    super.key,
    required this.icon,
    required this.title,
    this.details,
    required bool this.value,
    required this.onChanged,
  }) : letters = null,
       trailing = null,
       isDestructive = false,
       onPressed = null;

  final IconData icon;

  /// Shown instead of the icon.
  final String? letters;
  final String title;
  final String? details;
  final Widget? trailing;

  /// Whether a press leads to a delete.
  final bool isDestructive;
  final VoidCallback? onPressed;
  final bool? value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final details = this.details;
    final value = this.value;
    final onChanged = this.onChanged;
    final item = ShadItem(
      decoration: onPressed == null
          ? ShadDecoration.none
          : ShadDecoration(
              border: ShadBorder.all(width: 0, color: colors.card),
              focusedBorder: ShadBorder.all(width: 1, color: colors.ring),
            ),
      hoverBackgroundColor: onPressed == null ? null : colors.accent,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      gap: 14,
      media: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: isDestructive
              ? colors.destructive.withValues(alpha: 0.1)
              : colors.muted,
          shape: BoxShape.circle,
        ),
        child: LettersOrIcon(
          letters: letters,
          style: theme.textTheme.small.copyWith(fontSize: 12),
          icon: icon,
          iconSize: 16,
          color: isDestructive ? colors.destructive : colors.foreground,
        ),
      ),
      title: Text(
        title,
        style: isDestructive ? TextStyle(color: colors.destructive) : null,
      ),
      actions: value == null
          ? trailing
          : ShadSwitch(
              value: value,
              enabled: onChanged != null,
              onChanged: onChanged,
            ),
      onPressed: onPressed,
      // As the child, the text keeps the icon centred.
      child: details == null
          ? null
          : ShadItemDescription(child: Text(details)),
    );
    if (value == null) return item;
    return MergeSemantics(
      child: MouseRegion(
        cursor: onChanged == null
            ? MouseCursor.defer
            : SystemMouseCursors.click,
        child: GestureDetector(
          excludeFromSemantics: true,
          behavior: HitTestBehavior.opaque,
          onTap: onChanged == null ? null : () => onChanged(!value),
          child: item,
        ),
      ),
    );
  }
}
