import '../../../domain/models/folder/selection_counts.dart';
import '../../../l10n/l10n.dart';
import '../view_models/move_viewmodel.dart';

/// Such as "1 folder and 2 items".
String countsText(
  AppLocalizations l10n, {
  required int folders,
  required int items,
}) {
  if (folders == 0) return l10n.itemCount(items);
  if (items == 0) return l10n.folderCount(folders);
  return l10n.folderContentsAnd(
    l10n.folderCount(folders),
    l10n.itemCount(items),
  );
}

extension MoveOutcomeText on MoveOutcome {
  String text(AppLocalizations l10n) => l10n.movedMessage(
    countsText(l10n, folders: counts.folders, items: counts.items),
    folder?.name ?? l10n.vaultTitle,
  );
}

extension MoveViewModelText on MoveViewModel {
  String title(AppLocalizations l10n) => switch (name) {
    final name? when name.isNotEmpty => l10n.moveTitle(name),
    _ => l10n.moveSelectedTitle(count),
  };

  /// Why the selection can't be moved here. Null when it can.
  String? problemText(AppLocalizations l10n) => switch (problem) {
    null => null,
    MoveAlreadyThere() =>
      folder == null ? l10n.moveAlreadyAtTop : l10n.moveAlreadyThere,
    MoveNameTaken(:final name) => l10n.moveNameTaken(name),
  };
}

extension SelectionCountsText on SelectionCounts {
  static const _maxNames = 5;

  int get _allFolders => folders + subfolders;
  int get _total => _allFolders + items;

  /// [selected] is how many entries the user selected.
  String title(AppLocalizations l10n, int selected) =>
      subfolders + itemsInside > 0
      ? l10n.selectionDeleteAllTitle(selected)
      : l10n.selectionDeleteTitle(selected);

  /// Such as "Servers, Staging and 2 inside".
  String _names(AppLocalizations l10n) {
    final names = [
      ...folderNames.take(_maxNames),
      if (folderNames.length > _maxNames) '…',
    ].join(', ');
    return subfolders == 0
        ? names
        : l10n.selectionFoldersInside(names, subfolders);
  }

  String text(AppLocalizations l10n) =>
      l10n.selectionDeleteText(_total, _contents(l10n));

  String _contents(AppLocalizations l10n) {
    final itemText = l10n.itemCount(items);
    if (folders == 0) return itemText;
    final folderText = '${l10n.folderCount(_allFolders)} (${_names(l10n)})';
    if (items == 0) return folderText;
    return l10n.folderContentsAnd(
      folderText,
      itemsInside == 0
          ? itemText
          : itemsInside == items
          ? l10n.selectionItemsAllInside(itemText)
          : folders == 1
          ? l10n.selectionItemsInside(
              itemText,
              itemsInside,
              folderNames.single,
            )
          : l10n.selectionItemsInsideFolders(itemText, itemsInside),
    );
  }

  /// A line for the folders and one for the items.
  List<String> lines(AppLocalizations l10n) => [
    if (folders > 0) '${l10n.folderCount(_allFolders)}: ${_names(l10n)}',
    if (items > 0)
      itemsInside == 0
          ? l10n.itemCount(items)
          : '${l10n.itemCount(items)} (${_insideText(l10n)})',
  ];

  String _insideText(AppLocalizations l10n) => folders == 1
      ? l10n.selectionInside(itemsInside, folderNames.single)
      : l10n.selectionInsideFolders(itemsInside);

  String textDesktop(AppLocalizations l10n) =>
      l10n.selectionDeleteTextDesktop(_total);

  /// Such as "Delete 1 folder and 3 items".
  String action(AppLocalizations l10n) => l10n.folderDeleteCountAction(
    countsText(l10n, folders: _allFolders, items: items),
  );
}
