import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../l10n/l10n.dart';

/// Returns true if the changes can be lost.
Future<bool?> showDiscardDialogIos(BuildContext context) {
  return showCupertinoDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = context.l10n;
      return CupertinoAlertDialog(
        title: Text(l10n.discardTitle),
        content: Text(l10n.discardText),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.keepEditingAction),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.discardAction),
          ),
        ],
      );
    },
  );
}
