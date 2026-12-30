import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/item/item_field.dart';
import '../../../../l10n/l10n.dart';
import '../../field_values.dart';
import '../../passkey_text.dart';
import 'delete_confirmation_desktop.dart';
import 'dialog_desktop.dart';
import 'read_only_field_desktop.dart';

/// Shows what is known about a passkey. Returns true if the user wants to
/// delete it and confirmed that.
Future<bool> openPasskeyDesktop(
  BuildContext context,
  ItemField passkey, {
  DateTime? lastUsed,
}) async {
  final l10n = context.l10n;
  final deletes = await showDialogDesktop<bool>(
    context: context,
    barrierLabel: l10n.closeAction,
    builder: (context) => ReadOnlyFieldDialogDesktop(
      title: passkey.label,
      subtitle: passkey.passkeyAccount,
      rows: [
        (label: l10n.passkeyWebsite, value: passkey.website),
        if (passkey.passkeyCreatedAt case final time?)
          (label: l10n.passkeyCreated, value: formatDay(time.toLocal())),
        if (lastUsed != null)
          (
            label: l10n.passkeyLastUsedDesktop,
            value: formatDay(lastUsed.toLocal()),
          ),
      ],
      note: l10n.passkeyNoteDesktop,
      actions: [
        ReadOnlyFieldButtonDesktop(
          icon: LucideIcons.trash2,
          label: l10n.passkeyDeleteAction,
          isDestructive: true,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    ),
  );
  if (deletes != true || !context.mounted) return false;
  final confirmed = await showDeleteConfirmationDesktop(
    context,
    title: l10n.passkeyDeleteTitle,
    text: passkey.deleteText(l10n),
    action: l10n.passkeyDeleteAction,
  );
  return confirmed ?? false;
}
