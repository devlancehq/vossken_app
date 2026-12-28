import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/item/vault_item.dart';
import '../../../../l10n/l10n.dart';
import '../item_details_text.dart';

/// Returns true if the item can be deleted.
Future<bool?> showDeleteDialogAndroid(BuildContext context, VaultItem item) {
  return showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = context.l10n;
      final theme = Theme.of(context);
      final error = theme.colorScheme.error;
      return AlertDialog(
        icon: Icon(Icons.delete_forever_outlined, color: error),
        title: Text(
          l10n.itemDeleteTitle(item.title(l10n)),
          textAlign: TextAlign.center,
        ),
        content: Text(l10n.itemDeleteText(item.fields.length)),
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
            child: Text(l10n.itemDeleteAction),
          ),
        ],
      );
    },
  );
}
