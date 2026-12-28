import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/item/item_field.dart';
import '../../../../l10n/l10n.dart';
import '../app_link.dart';
import 'read_only_field_android.dart';

/// Shows the app that a login is linked to. The user has confirmed a remove.
Future<AppLinkAction?> openAppLinkAndroid(
  BuildContext context,
  ItemField link, {
  bool canCopy = true,
}) async {
  final l10n = context.l10n;
  final action = await showModalBottomSheet<AppLinkAction>(
    context: context,
    showDragHandle: true,
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (context) => ReadOnlyFieldSheetAndroid(
      title: link.label,
      rows: [
        (
          icon: Icons.smartphone,
          value: link.packageName,
          label: l10n.appLinkPackage,
        ),
        (
          icon: link.appConfirmed
              ? Icons.verified_user_outlined
              : Icons.shield_outlined,
          value: link.appConfirmed ? l10n.appLinkChecked : l10n.appLinkPending,
          label: l10n.appLinkSignature,
        ),
      ],
      note: l10n.appLinkNoteAndroid,
      actions: [
        if (canCopy)
          ListTile(
            leading: Icon(
              Icons.content_copy,
              color: Theme.of(context).colorScheme.primary,
            ),
            title: Text(l10n.appLinkCopyAction),
            onTap: () => Navigator.of(context).pop(AppLinkAction.copy),
          ),
        DestructiveTileAndroid(
          icon: Icons.link_off,
          label: l10n.appLinkRemoveAction,
          onTap: () => Navigator.of(context).pop(AppLinkAction.remove),
        ),
      ],
    ),
  );
  if (action != AppLinkAction.remove) return action;
  if (!context.mounted) return null;
  final confirmed = await confirmFieldRemovalAndroid(
    context,
    title: l10n.appLinkRemoveTitle,
    text: l10n.appLinkRemoveText(link.packageName),
    action: l10n.appLinkRemoveAction,
  );
  return confirmed ? action : null;
}
