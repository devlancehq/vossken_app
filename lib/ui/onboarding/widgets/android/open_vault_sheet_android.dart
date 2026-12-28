import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../open_vault.dart';

Future<void> showOpenVaultSheetAndroid(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (context) => const OpenVaultSheetAndroid(),
  );
}

class OpenVaultSheetAndroid extends StatelessWidget {
  const OpenVaultSheetAndroid({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;
    final l10n = context.l10n;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              l10n.openVaultTitle,
              style: text.headlineSmall,
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              l10n.openVaultSubtitle,
              style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
          ),
          const SizedBox(height: 16),
          GroupedList(
            children: [
              ListTile(
                leading: const GroupedListIcon(Icons.devices_outlined),
                title: Text(l10n.openVaultJoinTitle),
                subtitle: Text(l10n.openVaultJoinSubtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => openVaultWith(context, Routes.joinVault),
              ),
              ListTile(
                leading: const GroupedListIcon(Icons.upload_file_outlined),
                title: Text(l10n.openVaultRestoreTitle),
                subtitle: Text(l10n.openVaultRestoreSubtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => openVaultWith(context, Routes.restoreVault),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
