import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../domain/models/item/item_field.dart';
import '../../../../l10n/l10n.dart';
import '../app_link.dart';
import 'icon_list_tile_ios.dart';
import 'read_only_field_ios.dart';

/// Shows the app that a login is linked to. The user has confirmed a remove.
Future<AppLinkAction?> openAppLinkIos(
  BuildContext context,
  ItemField link, {
  bool canCopy = true,
}) async {
  final l10n = context.l10n;
  final action = await showReadOnlyFieldIos<AppLinkAction>(
    context,
    title: link.label,
    rows: [
      (
        icon: CupertinoIcons.device_phone_portrait,
        value: link.packageName,
        label: l10n.appLinkPackage,
      ),
      (
        icon: link.appConfirmed
            ? CupertinoIcons.checkmark_shield
            : CupertinoIcons.shield,
        value: link.appConfirmed ? l10n.appLinkChecked : l10n.appLinkPending,
        label: l10n.appLinkSignature,
      ),
    ],
    note: l10n.appLinkNote,
    actions: (context) => [
      if (canCopy)
        IconListTileIos(
          icon: CupertinoIcons.doc_on_doc,
          title: l10n.appLinkCopyAction,
          subtitle: null,
          showChevron: false,
          onTap: () => Navigator.of(context).pop(AppLinkAction.copy),
        ),
      IconListTileIos(
        icon: CupertinoIcons.trash,
        title: l10n.appLinkRemoveAction,
        subtitle: null,
        showChevron: false,
        isDestructive: true,
        onTap: () => Navigator.of(context).pop(AppLinkAction.remove),
      ),
    ],
  );
  if (action != AppLinkAction.remove) return action;
  if (!context.mounted) return null;
  final confirmed = await confirmFieldRemovalIos(
    context,
    title: l10n.appLinkRemoveTitle,
    text: l10n.appLinkRemoveText(link.packageName),
    action: l10n.removeAction,
  );
  return confirmed ? action : null;
}
