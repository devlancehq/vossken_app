import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/item/item_field.dart';
import '../../../../l10n/l10n.dart';
import '../app_link.dart';
import 'delete_confirmation_desktop.dart';
import 'dialog_desktop.dart';
import 'read_only_field_desktop.dart';

/// Shows the app that a login is linked to. The user has confirmed a remove.
Future<AppLinkAction?> openAppLinkDesktop(
  BuildContext context,
  ItemField link, {
  bool canCopy = true,
}) async {
  final l10n = context.l10n;
  final action = await showDialogDesktop<AppLinkAction>(
    context: context,
    barrierLabel: l10n.closeAction,
    builder: (context) => ReadOnlyFieldDialogDesktop(
      title: link.label,
      rows: [
        (label: l10n.appLinkPackage, value: link.packageName),
        (
          label: l10n.appLinkSignature,
          value: link.appConfirmed ? l10n.appLinkChecked : l10n.appLinkPending,
        ),
      ],
      note: l10n.appLinkNote,
      actions: [
        ReadOnlyFieldButtonDesktop(
          icon: LucideIcons.trash2,
          label: l10n.appLinkRemoveAction,
          isDestructive: true,
          onPressed: () => Navigator.of(context).pop(AppLinkAction.remove),
        ),
        if (canCopy)
          ReadOnlyFieldButtonDesktop(
            icon: LucideIcons.copy,
            label: l10n.appLinkCopyActionDesktop,
            onPressed: () => Navigator.of(context).pop(AppLinkAction.copy),
          ),
      ],
    ),
  );
  if (action != AppLinkAction.remove) return action;
  if (!context.mounted) return null;
  final confirmed = await showDeleteConfirmationDesktop(
    context,
    title: l10n.appLinkRemoveTitle,
    text: l10n.appLinkRemoveText(link.packageName),
    action: l10n.appLinkRemoveAction,
  );
  return confirmed == true ? action : null;
}
