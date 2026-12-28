import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/item/item_field.dart';
import '../../../../l10n/l10n.dart';
import '../../item_icons.dart';
import '../../themes/desktop_theme.dart';
import 'selectable_row_desktop.dart';

/// A passkey or linked app among the fields of an item.
class ReadOnlyFieldRowDesktop extends StatelessWidget {
  const ReadOnlyFieldRowDesktop({
    super.key,
    required this.field,
    this.copied = false,
    required this.onPressed,
  });

  final ItemField field;

  /// Whether it was copied a moment ago.
  final bool copied;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    return SelectableRowDesktop(
      height: 63,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      onPressed: onPressed,
      child: Row(
        spacing: 14,
        children: [
          Icon(
            field.readOnlyDesktop,
            size: 20,
            color: colors.mutedForeground,
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  field.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DesktopTheme.captionStyle(context),
                ),
                Text(
                  field.readOnlyText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.muted.copyWith(
                    color: colors.foreground,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            copied ? LucideIcons.check : LucideIcons.chevronRight,
            size: 16,
            semanticLabel: copied ? context.l10n.fieldCopied : null,
            color: colors.mutedForeground,
          ),
        ],
      ),
    );
  }
}

/// The details of a field that can only be removed.
class ReadOnlyFieldDialogDesktop extends StatelessWidget {
  const ReadOnlyFieldDialogDesktop({
    super.key,
    required this.title,
    this.subtitle,
    required this.rows,
    required this.note,
    required this.actions,
  });

  final String title;
  final String? subtitle;
  final List<({String label, String value})> rows;
  final String note;

  /// Next to the button that closes the dialog.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme.muted.copyWith(color: colors.foreground);
    final box = BoxDecoration(
      border: Border.all(color: colors.border),
      borderRadius: BorderRadius.circular(8),
    );
    return ShadDialog(
      title: Text(title),
      description: subtitle == null ? null : Text(subtitle!),
      closeIcon: const SizedBox.shrink(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          DecoratedBox(
            decoration: box,
            child: Column(
              children: [
                for (final (index, (:label, :value)) in rows.indexed) ...[
                  if (index > 0) Container(height: 1, color: colors.border),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: MergeSemantics(
                      child: SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 16,
                          children: [
                            Text(label, style: theme.textTheme.muted),
                            Text(value, style: text),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: box,
            child: Row(
              spacing: 12,
              children: [
                Icon(
                  LucideIcons.lock,
                  size: 16,
                  color: colors.mutedForeground,
                ),
                Expanded(child: Text(note, style: text)),
              ],
            ),
          ),
          OverflowBar(
            alignment: MainAxisAlignment.spaceBetween,
            spacing: 8,
            overflowSpacing: 8,
            children: [
              Wrap(spacing: 8, runSpacing: 8, children: actions),
              ShadButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(context.l10n.doneAction),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A button for [ReadOnlyFieldDialogDesktop].
class ReadOnlyFieldButtonDesktop extends StatelessWidget {
  const ReadOnlyFieldButtonDesktop({
    super.key,
    required this.icon,
    required this.label,
    this.isDestructive = false,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final bool isDestructive;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = isDestructive
        ? ShadTheme.of(context).colorScheme.destructive
        : null;
    // Large text can need more room than there is.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: ShadButton.outline(
        leading: Icon(icon, size: 16),
        foregroundColor: color,
        hoverForegroundColor: color,
        onPressed: onPressed,
        child: Text(label),
      ),
    );
  }
}
