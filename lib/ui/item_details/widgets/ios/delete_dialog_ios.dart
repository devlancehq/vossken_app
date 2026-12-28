import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../domain/models/item/vault_item.dart';
import '../../../../l10n/l10n.dart';
import '../item_details_text.dart';

/// Returns true if the item can be deleted.
Future<bool?> showDeleteDialogIos(BuildContext context, VaultItem item) {
  return showCupertinoDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = context.l10n;
      return CupertinoAlertDialog(
        title: Text(l10n.itemDeleteTitle(item.title(l10n))),
        content: Text(l10n.itemDeleteText(item.fields.length)),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancelAction),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.itemDeleteAction),
          ),
        ],
      );
    },
  );
}
