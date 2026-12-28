import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../folder/widgets/android/folder_name_dialog_android.dart';
import 'create_sheet_android.dart';

/// Adds an item or a folder to a folder, or to the top level.
class NewButtonAndroid extends StatelessWidget {
  const NewButtonAndroid({
    super.key,
    this.folderId,
    this.folderPath = const [],
  });

  /// Null for the top level.
  final String? folderId;

  /// Folder names from the top down to [folderId].
  final List<String> folderPath;

  Future<void> _create(BuildContext context) async {
    final choice = await showCreateSheetAndroid(context);
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case CreateChoice.item:
        unawaited(context.push(Routes.newItemIn(folderId)));
      case CreateChoice.folder:
        await showFolderNameDialogAndroid(
          context,
          parentId: folderId,
          parentPath: folderPath,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return FloatingActionButton.extended(
      // Two pages with this button can be visible during a transition.
      heroTag: null,
      onPressed: () => unawaited(_create(context)),
      backgroundColor: colors.primary,
      foregroundColor: colors.onPrimary,
      icon: const Icon(Icons.add),
      label: Text(context.l10n.newAction),
    );
  }
}
