import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/folder/folder.dart';
import '../../../../domain/models/item/item_summary.dart';
import '../../../../domain/models/item/search_result.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/item_icons.dart';
import '../../../core/item_letters.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../../core/ui/field_match_line.dart';
import '../../../core/ui/folder_path_line.dart';
import '../../../selection/view_models/selection.dart';
import '../vault_text.dart';

/// The folders and items directly in one place. A tap opens them, or selects
/// them while [selection] is active.
class EntryListAndroid extends StatelessWidget {
  const EntryListAndroid({
    super.key,
    required this.folders,
    required this.items,
    required this.itemsTitle,
    required this.subfolderCount,
    required this.selection,
  });

  final List<Folder> folders;
  final List<ItemSummary> items;
  final String itemsTitle;

  /// Folders directly in the folder with this id.
  final int Function(String id) subfolderCount;
  final Selection selection;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (folders.isNotEmpty) ...[
          GroupedListHeader(l10n.vaultFolders),
          GroupedList(
            children: [
              for (final folder in folders)
                EntryRowAndroid(
                  key: ValueKey(folder.id),
                  icon: const GroupedListIcon(Icons.folder),
                  title: folder.name,
                  subtitle: contentsText(
                    l10n,
                    folders: subfolderCount(folder.id),
                    items: folder.items,
                  ),
                  selection: selection,
                  id: folder.id,
                  onTap: () =>
                      unawaited(context.push(Routes.folder(folder.id))),
                ),
            ],
          ),
        ],
        if (items.isNotEmpty) ...[
          GroupedListHeader(itemsTitle),
          GroupedList(
            children: [
              for (final item in items)
                EntryRowAndroid(
                  key: ValueKey(item.id),
                  icon: GroupedListIcon(
                    item.icon.android,
                    letters: itemLetters(item.name),
                  ),
                  title: item.title(l10n),
                  subtitle: item.details(l10n),
                  selection: selection,
                  id: item.id,
                  onTap: () => unawaited(context.push(Routes.item(item.id))),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class EntryRowAndroid extends StatelessWidget {
  const EntryRowAndroid({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.match,
    this.folderPath,
    this.selection,
    this.id,
    required this.onTap,
  }) : assert(selection == null || id != null);

  final Widget icon;
  final String title;
  final String? subtitle;

  /// The field that a search found, on a line of its own unless it is null.
  final FieldMatch? match;

  /// Shown on a line of its own unless it is null.
  final List<String>? folderPath;

  /// Lets the row be selected by its [id]. A long press begins with it.
  final Selection? selection;
  final String? id;

  /// Null if the row can't be used here.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final match = this.match;
    final folderPath = this.folderPath;
    final smallStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final subtitle = this.subtitle == null
        ? null
        : Text(
            this.subtitle!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          );
    final selection = this.selection;
    final isSelecting = selection != null && selection.isActive;
    final isSelected = isSelecting && selection.contains(id!);
    final tile = ListTile(
      leading: icon,
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: folderPath == null && match == null
          ? subtitle
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                ?subtitle,
                if (match != null)
                  FieldMatchLine(
                    match: match,
                    icon: Icons.manage_search,
                    hiddenIcon: Icons.lock_outlined,
                    style: smallStyle,
                  ),
                if (folderPath != null)
                  FolderPathLine(
                    path: folderPath,
                    folderIcon: Icons.folder_outlined,
                    noFolderIcon: Icons.folder_off_outlined,
                    style: smallStyle,
                  ),
              ],
            ),
      trailing: isSelecting
          ? IgnorePointer(
              child: ExcludeSemantics(
                child: Checkbox(value: isSelected, onChanged: (_) {}),
              ),
            )
          : onTap == null
          ? null
          : const Icon(Icons.chevron_right),
      onTap: isSelecting ? () => selection.toggle(id!) : onTap,
      onLongPress: selection == null || isSelecting
          ? null
          : () => selection.start(id),
    );
    if (onTap == null) return Opacity(opacity: 0.5, child: tile);
    return isSelecting
        ? MergeSemantics(
            child: Semantics(checked: isSelected, child: tile),
          )
        : tile;
  }
}
