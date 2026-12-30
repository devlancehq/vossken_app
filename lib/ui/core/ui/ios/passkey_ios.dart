import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../domain/models/item/item_field.dart';
import '../../../../l10n/l10n.dart';
import '../../field_values.dart';
import '../../passkey_text.dart';
import 'icon_list_tile_ios.dart';
import 'read_only_field_ios.dart';

/// Shows what is known about a passkey. Returns true if the user wants to
/// delete it and confirmed that.
Future<bool> openPasskeyIos(
  BuildContext context,
  ItemField passkey, {
  DateTime? lastUsed,
}) async {
  final l10n = context.l10n;
  final deletes = await showReadOnlyFieldIos<bool>(
    context,
    title: passkey.label,
    subtitle: passkey.passkeyAccount,
    rows: [
      (
        icon: CupertinoIcons.link,
        value: passkey.website,
        label: l10n.passkeyWebsite,
      ),
      if (passkey.passkeyCreatedAt case final time?)
        (
          icon: CupertinoIcons.calendar,
          value: formatDay(time.toLocal()),
          label: l10n.passkeyCreated,
        ),
      if (lastUsed != null)
        (
          icon: CupertinoIcons.clock,
          value: formatDay(lastUsed.toLocal()),
          label: l10n.passkeyLastUsed,
        ),
    ],
    note: l10n.passkeyNote,
    actions: (context) => [
      IconListTileIos(
        icon: CupertinoIcons.trash,
        title: l10n.passkeyDeleteAction,
        subtitle: null,
        showChevron: false,
        isDestructive: true,
        onTap: () => Navigator.of(context).pop(true),
      ),
    ],
  );
  if (deletes != true || !context.mounted) return false;
  return confirmFieldRemovalIos(
    context,
    title: l10n.passkeyDeleteTitle,
    text: passkey.deleteText(l10n),
    action: l10n.deleteAction,
  );
}
