import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/folder/selection_counts.dart';
import '../../../../l10n/l10n.dart';
import '../selection_text.dart';

/// Returns true if everything that is selected can be deleted.
Future<bool?> showSelectionDeleteDialogAndroid(
  BuildContext context,
  SelectionCounts counts,
  int selected,
) {
  return showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = context.l10n;
      final theme = Theme.of(context);
      final error = theme.colorScheme.error;
      return AlertDialog(
        icon: Icon(Icons.delete_forever_outlined, color: error),
        title: Text(counts.title(l10n, selected), textAlign: TextAlign.center),
        content: Text(counts.text(l10n)),
        contentTextStyle: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
        scrollable: true,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancelAction),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: error),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              selected == 1 ? l10n.deleteAction : l10n.folderDeleteAllAction,
            ),
          ),
        ],
      );
    },
  );
}
