import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../domain/models/item/item_field.dart';
import '../../../../l10n/l10n.dart';
import '../../item_icons.dart';
import '../../themes/ios_theme.dart';
import 'icon_list_tile_ios.dart';
import 'modal_sheet_ios.dart';
import 'page_note_ios.dart';
import 'sheet_header_ios.dart';

/// A passkey or linked app among the fields of an item.
class ReadOnlyFieldTileIos extends StatelessWidget {
  const ReadOnlyFieldTileIos({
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
    final theme = CupertinoTheme.of(context);
    return MergeSemantics(
      child: CupertinoListTile(
        padding: const EdgeInsetsDirectional.only(start: 16, end: 14),
        leadingSize: 24,
        leadingToTitle: 12,
        leading: Icon(
          field.readOnlyIos,
          size: 24,
          color: theme.primaryColor,
        ),
        title: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 1,
            children: [
              Text(
                field.label,
                style: theme.textTheme.footnote.copyWith(
                  color: CupertinoColors.secondaryLabel.resolveFrom(context),
                ),
              ),
              Text(
                field.readOnlyText,
                maxLines: 4,
                style: theme.textTheme.textStyle.copyWith(height: 22 / 17),
              ),
            ],
          ),
        ),
        trailing: copied
            ? Icon(
                CupertinoIcons.checkmark_alt,
                size: 20,
                color: theme.primaryColor,
                semanticLabel: context.l10n.fieldCopied,
              )
            : const CupertinoListTileChevron(),
        onTap: onTap,
      ),
    );
  }
}

/// Shows the details of a field that can only be removed.
Future<T?> showReadOnlyFieldIos<T>(
  BuildContext context, {
  required String title,
  String? subtitle,
  required List<({IconData icon, String value, String label})> rows,
  required String note,
  required List<Widget> Function(BuildContext context) actions,
}) => showModalSheetIos<T>(
  context: context,
  header: Builder(
    builder: (context) => SheetHeaderIos(
      leading: const SizedBox.shrink(),
      title: title,
      trailing: BarTextButtonIos.main(
        label: context.l10n.doneAction,
        onPressed: () => Navigator.of(context).pop(),
      ),
    ),
  ),
  builder: (context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        if (subtitle != null)
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: CupertinoTheme.of(context).textTheme.subheadline.copyWith(
              color: IosTheme.supportingText.resolveFrom(context),
            ),
          ),
        _Section([
          for (final row in rows)
            IconListTileIos(
              icon: row.icon,
              title: row.value,
              titleLines: 2,
              subtitle: row.label,
            ),
        ]),
        PageNoteIos(note, icon: CupertinoIcons.lock),
        _Section(actions(context)),
      ],
    ),
  ),
);

class _Section extends StatelessWidget {
  const _Section(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => CupertinoListSection.insetGrouped(
    margin: EdgeInsets.zero,
    topMargin: 0,
    additionalDividerMargin: IconListTileIos.additionalDividerMargin,
    children: children,
  );
}

/// Asks before a field is removed. True if the user confirmed that.
Future<bool> confirmFieldRemovalIos(
  BuildContext context, {
  required String title,
  required String text,
  required String action,
}) async {
  final confirmed = await showCupertinoDialog<bool>(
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
    return CupertinoAlertDialog(
      title: Text(title),
      content: Text(text),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(context.l10n.cancelAction),
        ),
        CupertinoDialogAction(
          isDestructiveAction: true,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(action),
        ),
      ],
    );
  }
}
