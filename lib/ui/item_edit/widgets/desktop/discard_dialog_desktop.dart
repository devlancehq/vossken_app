import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/ui/desktop/dialog_desktop.dart';

/// Returns true if the changes can be lost.
Future<bool?> showDiscardDialogDesktop(BuildContext context) {
  return showDialogDesktop<bool>(
    context: context,
    barrierLabel: context.l10n.keepEditingAction,
    builder: (context) {
      final l10n = context.l10n;
      return ShadDialog(
        title: Text(l10n.discardTitle),
        // As wide as the other dialogs.
        description: SizedBox(
          width: double.infinity,
          child: Text(l10n.discardText),
        ),
        closeIcon: const SizedBox.shrink(),
        actions: [
          ShadButton.outline(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.keepEditingAction),
          ),
          ShadButton.destructive(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.discardAction),
          ),
        ],
      );
    },
  );
}
