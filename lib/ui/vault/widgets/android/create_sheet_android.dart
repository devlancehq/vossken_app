import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/ui/android/grouped_list_android.dart';

enum CreateChoice { item, folder }

Future<CreateChoice?> showCreateSheetAndroid(BuildContext context) {
  return showModalBottomSheet<CreateChoice>(
    context: context,
    showDragHandle: true,
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (context) => const CreateSheetAndroid(),
  );
}

class CreateSheetAndroid extends StatelessWidget {
  const CreateSheetAndroid({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(l10n.createTitle, style: theme.textTheme.titleLarge),
                  Text(
                    l10n.createSubtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GroupedList(
              children: [
                ListTile(
                  leading: const GroupedListIcon(Icons.post_add),
                  title: Text(l10n.newItemTitle),
                  subtitle: Text(l10n.newItemSubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).pop(CreateChoice.item),
                ),
                ListTile(
                  leading: const GroupedListIcon(
                    Icons.create_new_folder_outlined,
                  ),
                  title: Text(l10n.newFolderTitle),
                  subtitle: Text(l10n.newFolderSubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).pop(CreateChoice.folder),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
