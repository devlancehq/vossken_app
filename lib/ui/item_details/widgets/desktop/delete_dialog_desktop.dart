import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/item/vault_item.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/ui/desktop/dialog_desktop.dart';
import '../item_details_text.dart';

/// Returns true if the item can be deleted.
Future<bool?> showDeleteDialogDesktop(BuildContext context, VaultItem item) {
  return showDialogDesktop<bool>(
    context: context,
    barrierLabel: context.l10n.cancelAction,
    builder: (context) {
      final l10n = context.l10n;
      return ShadDialog(
        title: Row(
          spacing: 12,
          children: [
            Icon(
              LucideIcons.trash2,
              size: 20,
              color: ShadTheme.of(context).colorScheme.destructive,
            ),
            Expanded(child: Text(l10n.itemDeleteTitle(item.title(l10n)))),
          ],
        ),
        // As wide as the other dialogs.
        description: SizedBox(
          width: double.infinity,
          child: Text(l10n.itemDeleteText(item.fields.length)),
        ),
        closeIcon: const SizedBox.shrink(),
        actions: [
          ShadButton.outline(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancelAction),
          ),
          ShadButton.destructive(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.itemDeleteAction),
          ),
        ],
      );
    },
  );
}
