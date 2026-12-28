import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/ui/desktop/shortcut_desktop.dart';
import '../../../folder/widgets/desktop/folder_name_dialog_desktop.dart';
import '../../../search/widgets/desktop/search_dialog_desktop.dart';
import '../../../vault/view_models/vault_viewmodel.dart';
import '../app_section.dart';
import 'sidebar_desktop.dart';

/// The sidebar next to the current section.
class AppShellDesktop extends StatelessWidget {
  const AppShellDesktop({
    super.key,
    required this.viewModel,
    required this.navigationShell,
  });

  final VaultViewModel viewModel;
  final StatefulNavigationShell navigationShell;

  void _search(BuildContext context) => unawaited(
    showSearchDialogDesktop(
      context,
      onOpenFolder: (id) {
        navigationShell.open(AppSection.vault);
        viewModel.openFolder(id);
      },
      onOpenItem: (entry) {
        navigationShell.open(AppSection.vault);
        viewModel.openItemIn(entry.folderId, entry.item.id);
      },
    ),
  );

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, child) => CallbackShortcuts(
        bindings: {
          commandShortcut(LogicalKeyboardKey.keyN): () {
            navigationShell.open(AppSection.vault);
            viewModel.startNewItem();
          },
          commandShortcut(LogicalKeyboardKey.keyK): () => _search(context),
          commandShortcut(LogicalKeyboardKey.keyL): viewModel.lock.execute,
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              viewModel.selection.stop(),
          // A text field needs these keys itself.
          if (navigationShell.section == AppSection.vault &&
              !viewModel.isEditing)
            commandShortcut(LogicalKeyboardKey.keyA): () =>
                viewModel.selection.selectAll(),
          const SingleActivator(LogicalKeyboardKey.f2): () {
            final folder = viewModel.folder;
            if (folder == null ||
                navigationShell.section != AppSection.vault) {
              return;
            }
            unawaited(showFolderNameDialogDesktop(context, folder: folder));
          },
        },
        child: child!,
      ),
      child: ColoredBox(
        color: colors.card,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SidebarDesktop(
              viewModel: viewModel,
              section: navigationShell.section,
              onOpenSection: navigationShell.open,
              onSearch: () => _search(context),
            ),
            Expanded(child: navigationShell),
          ],
        ),
      ),
    );
  }
}
