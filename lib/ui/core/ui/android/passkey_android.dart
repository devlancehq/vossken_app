import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/item/item_field.dart';
import '../../../../l10n/l10n.dart';
import '../../field_values.dart';
import '../../passkey_text.dart';
import 'read_only_field_android.dart';

/// Shows what is known about a passkey. Returns true if the user wants to
/// delete it and confirmed that.
Future<bool> openPasskeyAndroid(
  BuildContext context,
  ItemField passkey, {
  DateTime? lastUsed,
}) async {
  final l10n = context.l10n;
  final deletes = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (context) => ReadOnlyFieldSheetAndroid(
      title: passkey.label,
      subtitle: passkey.passkeyAccount,
      rows: [
        (
          icon: Icons.link,
          value: passkey.website,
          label: l10n.passkeyWebsite,
        ),
        if (passkey.passkeyCreatedAt case final time?)
          (
            icon: Icons.calendar_today_outlined,
            value: formatDay(time.toLocal()),
            label: l10n.passkeyCreated,
          ),
        if (lastUsed != null)
          (
            icon: Icons.history,
            value: formatDay(lastUsed.toLocal()),
            label: l10n.passkeyLastUsed,
          ),
      ],
      note: l10n.passkeyNoteAndroid,
      actions: [
        DestructiveTileAndroid(
          icon: Icons.delete_outlined,
          label: l10n.passkeyDeleteAction,
          onTap: () => Navigator.of(context).pop(true),
        ),
      ],
    ),
  );
  if (deletes != true || !context.mounted) return false;
  return confirmFieldRemovalAndroid(
    context,
    title: l10n.passkeyDeleteTitle,
    text: passkey.deleteText(l10n),
    action: l10n.passkeyDeleteAction,
  );
}
