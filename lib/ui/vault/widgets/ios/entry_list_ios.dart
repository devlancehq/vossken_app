import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../domain/models/folder/folder.dart';
import '../../../../domain/models/item/item_summary.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/item_icons.dart';
import '../../../core/item_letters.dart';
import '../../../core/ui/ios/icon_list_tile_ios.dart';
import '../../../core/ui/ios/section_caption_ios.dart';
import '../../../selection/view_models/selection.dart';
import '../vault_text.dart';

/// The folders and items directly in one place. A tap opens them, or selects
/// them while [selection] is active.
class EntryListIos extends StatelessWidget {
  const EntryListIos({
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
    final isSelecting = selection.isActive;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (folders.isNotEmpty)
          EntrySectionIos(
            title: l10n.vaultFolders,
            checkable: isSelecting,
            children: [
              for (final folder in folders)
                IconListTileIos(
                  key: ValueKey(folder.id),
                  icon: CupertinoIcons.folder,
                  title: folder.name,
                  subtitle: contentsText(
                    l10n,
                    folders: subfolderCount(folder.id),
                    items: folder.items,
                  ),
                  checked: isSelecting ? selection.contains(folder.id) : null,
                  onTap: isSelecting
                      ? () => selection.toggle(folder.id)
                      : () => unawaited(
                          context.push(Routes.folder(folder.id)),
                        ),
                  onLongPress: () => selection.start(folder.id),
                ),
            ],
          ),
        if (items.isNotEmpty)
          EntrySectionIos(
            title: itemsTitle,
            checkable: isSelecting,
            children: [
              for (final item in items)
                IconListTileIos(
                  key: ValueKey(item.id),
                  icon: item.icon.ios,
                  letters: itemLetters(item.name),
                  circled: true,
                  title: item.title(l10n),
                  subtitle: item.details(l10n),
                  subtitleLines: 1,
                  checked: isSelecting ? selection.contains(item.id) : null,
                  onTap: isSelecting
                      ? () => selection.toggle(item.id)
                      : () => unawaited(context.push(Routes.item(item.id))),
                  onLongPress: () => selection.start(item.id),
                ),
            ],
          ),
      ],
    );
  }
}

class EntrySectionIos extends StatelessWidget {
  const EntrySectionIos({
    super.key,
    this.title,
    this.checkable = false,
    required this.children,
  });

  final String? title;

  /// Whether the rows have a check mark.
  final bool checkable;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 28, 4, 14),
            child: Semantics(
              header: true,
              child: SectionCaptionIos(title.toUpperCase()),
            ),
          ),
        CupertinoListSection.insetGrouped(
          margin: EdgeInsets.zero,
          topMargin: 0,
          additionalDividerMargin:
              IconListTileIos.additionalDividerMargin +
              (checkable ? IconListTileIos.checkWidth : 0),
          children: children,
        ),
      ],
    );
  }
}
