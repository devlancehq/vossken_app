import 'package:flutter/widgets.dart';

import '../../../../domain/models/folder/folder_deletion.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/ui/desktop/delete_confirmation_desktop.dart';
import '../folder_text.dart';

/// Returns true if the folder can be deleted.
Future<bool?> showFolderDeleteDialogDesktop(
  BuildContext context,
  FolderDeletion deletion,
) {
  final l10n = context.l10n;
  final isEmpty = deletion.isEmptyFolder;
  return showDeleteConfirmationDesktop(
    context,
    title: deletion.title(l10n),
    lines: [
      if (!isEmpty)
        '${l10n.folderCount(deletion.folderNames.length)}: ${deletion.names}',
      if (deletion.items > 0) l10n.itemCount(deletion.items),
    ],
    text: isEmpty ? l10n.folderDeleteEmptyText : l10n.folderDeleteTextDesktop,
    action: isEmpty
        ? l10n.folderDeleteAction
        : l10n.folderDeleteCountAction(deletion.contents(l10n)),
  );
}
