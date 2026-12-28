import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../domain/models/folder/selection_counts.dart';
import '../../../../l10n/l10n.dart';
import '../selection_text.dart';

/// Returns true if everything that is selected can be deleted.
Future<bool?> showSelectionDeleteDialogIos(
  BuildContext context,
  SelectionCounts counts,
  int selected,
) {
  return showCupertinoDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = context.l10n;
      return CupertinoAlertDialog(
        title: Text(counts.title(l10n, selected)),
        content: Text(counts.text(l10n)),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancelAction),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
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
