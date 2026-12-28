import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/import_foreign/column_kind.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/item_icons.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../import_foreign_text.dart';

/// Lets the user pick what a column becomes. Null when they keep [current].
Future<ColumnKind?> showColumnKindSheetAndroid(
  BuildContext context, {
  required String title,
  required ColumnKind current,
}) => showModalBottomSheet<ColumnKind>(
  context: context,
  showDragHandle: true,
  useRootNavigator: true,
  useSafeArea: true,
  isScrollControlled: true,
  builder: (context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(title, style: theme.textTheme.titleLarge),
            ),
            const SizedBox(height: 16),
            GroupedList(
              children: [
                for (final kind in ColumnKind.values)
                  Semantics(
                    selected: kind == current,
                    child: ListTile(
                      minTileHeight: 56,
                      leading: Icon(
                        kind.icon?.android ?? Icons.block,
                        color: primary,
                      ),
                      title: Text(kind.label(context.l10n)),
                      trailing: kind == current
                          ? Icon(Icons.check, color: primary)
                          : null,
                      onTap: () => Navigator.of(context).pop(kind),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  },
);
