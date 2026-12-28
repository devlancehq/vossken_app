import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import 'dialog_desktop.dart';

/// Asks before a delete. Returns true if it can go on.
Future<bool?> showDeleteConfirmationDesktop(
  BuildContext context, {
  required String title,
  List<String> lines = const [],
  required String text,
  required String action,
}) {
  return showDialogDesktop<bool>(
    context: context,
    barrierLabel: context.l10n.cancelAction,
    builder: (context) {
      final theme = ShadTheme.of(context);
      final colors = theme.colorScheme;
      return ShadDialog(
        title: Row(
          spacing: 12,
          children: [
            Icon(LucideIcons.trash2, size: 20, color: colors.destructive),
            Expanded(child: Text(title)),
          ],
        ),
        closeIcon: const SizedBox.shrink(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            // What is deleted.
            if (lines.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: colors.destructive.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  lines.join('\n'),
                  style: theme.textTheme.small.copyWith(
                    color: colors.destructive,
                  ),
                ),
              ),
            Text(text, style: theme.textTheme.muted),
            // The label can be long.
            OverflowBar(
              alignment: MainAxisAlignment.end,
              overflowAlignment: OverflowBarAlignment.end,
              spacing: 8,
              overflowSpacing: 8,
              children: [
                ShadButton.outline(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(context.l10n.cancelAction),
                ),
                // Large text can need more room than there is.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: ShadButton.destructive(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: Text(action),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}
