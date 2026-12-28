import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/ui/ios/menu_button_ios.dart';
import '../../../folder/widgets/ios/folder_name_dialog_ios.dart';

/// Adds an item or a folder to a folder, or to the top level.
class CreateMenuIos extends StatelessWidget {
  const CreateMenuIos({
    super.key,
    this.folderId,
    this.folderPath = const [],
  });

  /// Null for the top level.
  final String? folderId;

  /// Folder names from the top down to [folderId].
  final List<String> folderPath;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MenuButtonIos(
      icon: CupertinoIcons.add,
      label: l10n.newAction,
      children: [
        CupertinoMenuItem(
          trailing: const Icon(CupertinoIcons.square_pencil),
          onPressed: () => context.push(Routes.newItemIn(folderId)),
          child: Text(l10n.newItemTitle),
        ),
        CupertinoMenuItem(
          trailing: const Icon(CupertinoIcons.folder_badge_plus),
          onPressed: () => unawaited(
            showFolderNameDialogIos(
              context,
              parentId: folderId,
              parentPath: folderPath,
            ),
          ),
          child: Text(l10n.newFolderTitle),
        ),
      ],
    );
  }
}
