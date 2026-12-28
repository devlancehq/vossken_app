import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/folder/folder_deletion.dart';
import '../../../../l10n/l10n.dart';
import '../folder_text.dart';

/// Returns true if the folder can be deleted.
Future<bool?> showFolderDeleteDialogAndroid(
  BuildContext context,
  FolderDeletion deletion,
) {
  return showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = context.l10n;
      final theme = Theme.of(context);
      final error = theme.colorScheme.error;
      return AlertDialog(
        icon: Icon(Icons.delete_forever_outlined, color: error),
        title: Text(deletion.title(l10n), textAlign: TextAlign.center),
        content: Text(deletion.text(l10n)),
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
              deletion.isEmptyFolder
                  ? l10n.folderDeleteAction
                  : l10n.folderDeleteAllAction,
            ),
          ),
        ],
      );
    },
  );
}
