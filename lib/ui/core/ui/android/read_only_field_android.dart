import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/item/item_field.dart';
import '../../../../l10n/l10n.dart';
import '../../item_icons.dart';
import 'grouped_list_android.dart';
import 'page_note_android.dart';

/// A passkey or linked app among the fields of an item.
class ReadOnlyFieldTileAndroid extends StatelessWidget {
  const ReadOnlyFieldTileAndroid({
    super.key,
    required this.field,
    this.copied = false,
    required this.onTap,
  });

  final ItemField field;

  /// Whether it was copied a moment ago.
  final bool copied;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return MergeSemantics(
      child: ListTile(
        minTileHeight: 72,
        leading: Icon(field.readOnlyAndroid, color: colors.primary),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 2,
          children: [
            Text(
              field.label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            Text(
              field.readOnlyText,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurface,
              ),
            ),
          ],
        ),
        trailing: copied
            ? Icon(Icons.check, semanticLabel: context.l10n.fieldCopied)
            : const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

/// The details of a field that can only be removed.
class ReadOnlyFieldSheetAndroid extends StatelessWidget {
  const ReadOnlyFieldSheetAndroid({
    super.key,
    required this.title,
    this.subtitle,
    required this.rows,
    required this.note,
    required this.actions,
  });

  final String title;
  final String? subtitle;
  final List<({IconData icon, String value, String label})> rows;
  final String note;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Semantics(
                    header: true,
                    child: Text(title, style: theme.textTheme.titleLarge),
                  ),
                  if (subtitle case final subtitle?)
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            GroupedList(
              children: [
                for (final row in rows)
                  ListTile(
                    leading: Icon(row.icon, color: colors.primary),
                    title: Text(row.value),
                    subtitle: Text(row.label),
                  ),
              ],
            ),
            PageNoteAndroid(note, icon: Icons.lock_outline),
            GroupedList(children: actions),
          ],
        ),
      ),
    );
  }
}

class DestructiveTileAndroid extends StatelessWidget {
  const DestructiveTileAndroid({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      iconColor: error,
      textColor: error,
      onTap: onTap,
    );
  }
}

/// Asks before a field is removed. True if the user confirmed that.
Future<bool> confirmFieldRemovalAndroid(
  BuildContext context, {
  required String title,
  required String text,
  required String action,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => _RemoveDialog(title, text, action),
  );
  return confirmed ?? false;
}

class _RemoveDialog extends StatelessWidget {
  const _RemoveDialog(this.title, this.text, this.action);

  final String title;
  final String text;
  final String action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final error = theme.colorScheme.error;
    return AlertDialog(
      icon: Icon(Icons.delete_forever_outlined, color: error),
      title: Text(title, textAlign: TextAlign.center),
      content: Text(text),
      contentTextStyle: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
      scrollable: true,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(context.l10n.cancelAction),
        ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: error),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(action),
        ),
      ],
    );
  }
}
