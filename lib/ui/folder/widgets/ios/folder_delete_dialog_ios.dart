import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../domain/models/folder/folder_deletion.dart';
import '../../../../l10n/l10n.dart';
import '../folder_text.dart';

/// Returns true if the folder can be deleted.
Future<bool?> showFolderDeleteDialogIos(
  BuildContext context,
  FolderDeletion deletion,
) {
  return showCupertinoDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = context.l10n;
      return CupertinoAlertDialog(
        title: Text(deletion.title(l10n)),
        content: Text(deletion.text(l10n)),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancelAction),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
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
