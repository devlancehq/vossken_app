import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';

/// Returns true if the changes can be lost.
Future<bool?> showDiscardDialogAndroid(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = context.l10n;
      return AlertDialog(
        title: Text(l10n.discardTitle),
        content: Text(l10n.discardText),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.keepEditingAction),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.discardAction),
          ),
        ],
      );
    },
  );
}
