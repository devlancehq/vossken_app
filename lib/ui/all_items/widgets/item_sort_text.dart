import '../../../domain/models/item/item_sort.dart';
import '../../../l10n/l10n.dart';

extension ItemSortText on ItemSort {
  String label(AppLocalizations l10n) => switch (this) {
    ItemSort.name => l10n.sortByName,
    ItemSort.recentlyChanged => l10n.sortByChanged,
    ItemSort.recentlyAdded => l10n.sortByAdded,
    ItemSort.folder => l10n.sortByFolder,
  };
}
