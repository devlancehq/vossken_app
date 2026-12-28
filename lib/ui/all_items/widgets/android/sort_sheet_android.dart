import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/item/item_sort.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../item_sort_text.dart';

/// Lets the user pick an order. Null when they keep [current].
Future<ItemSort?> showSortSheetAndroid(
  BuildContext context, {
  required ItemSort current,
}) => showModalBottomSheet<ItemSort>(
  context: context,
  showDragHandle: true,
  useRootNavigator: true,
  useSafeArea: true,
  isScrollControlled: true,
  builder: (context) => _SortSheet(current: current),
);

class _SortSheet extends StatelessWidget {
  const _SortSheet({required this.current});

  final ItemSort current;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(l10n.sortTitle, style: theme.textTheme.titleLarge),
            ),
            const SizedBox(height: 16),
            GroupedList(
              children: [
                for (final sort in ItemSort.values)
                  Semantics(
                    selected: sort == current,
                    child: ListTile(
                      minTileHeight: 56,
                      leading: Icon(_icon(sort), color: primary),
                      title: Text(sort.label(l10n)),
                      trailing: sort == current
                          ? Icon(Icons.check, color: primary)
                          : null,
                      onTap: () => Navigator.of(context).pop(sort),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static IconData _icon(ItemSort sort) => switch (sort) {
    ItemSort.name => Icons.sort_by_alpha,
    ItemSort.recentlyChanged => Icons.update,
    ItemSort.recentlyAdded => Icons.schedule,
    ItemSort.folder => Icons.folder_outlined,
  };
}
