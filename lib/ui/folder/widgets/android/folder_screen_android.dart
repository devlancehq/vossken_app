import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/folder/folder.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../../utils/result.dart';
import '../../../core/ui/android/error_snack_bar_android.dart';
import '../../../core/ui/centered_scroll_view.dart';
import '../../../core/ui/retry_view.dart';
import '../../../selection/widgets/android/selection_app_bar_android.dart';
import '../../../selection/widgets/selection_actions.dart';
import '../../../vault/widgets/android/entry_list_android.dart';
import '../../../vault/widgets/android/new_button_android.dart';
import '../../view_models/folder_viewmodel.dart';
import '../folder_deleter.dart';
import 'folder_delete_dialog_android.dart';
import 'folder_name_dialog_android.dart';

class FolderScreenAndroid extends StatelessWidget {
  const FolderScreenAndroid({
    super.key,
    required this.viewModel,
    required this.actions,
  });

  final FolderViewModel viewModel;
  final SelectionActionsState actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final folder = viewModel.folder;
    final error = switch (viewModel.load.result) {
      Error(:final error) => error,
      _ => null,
    };
    final selection = viewModel.selection;
    return Scaffold(
      appBar: selection.isActive
          ? SelectionAppBarAndroid(selection: selection, actions: actions)
          : AppBar(
              actionsPadding: const EdgeInsetsDirectional.only(end: 4),
              actions: [
                IconButton(
                  onPressed: () => unawaited(
                    context.push(Routes.search(viewModel.folderId)),
                  ),
                  tooltip: l10n.searchAction,
                  icon: const Icon(Icons.search),
                ),
                if (folder != null)
                  _Menu(
                    folder: folder,
                    onSelect: viewModel.isEmpty ? null : selection.start,
                    onMove: () => unawaited(actions.move(folder.id)),
                  ),
              ],
            ),
      floatingActionButton:
          error != null || folder == null || selection.isActive
          ? null
          : NewButtonAndroid(
              folderId: folder.id,
              folderPath: [...viewModel.parentPath, folder.name],
            ),
      body: error != null
          ? RetryView(error: error, onRetry: viewModel.load.execute)
          : folder == null
          ? null
          : _Contents(viewModel: viewModel, folder: folder),
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu({
    required this.folder,
    required this.onSelect,
    required this.onMove,
  });

  final Folder folder;

  /// Null when there is nothing to select.
  final VoidCallback? onSelect;
  final VoidCallback onMove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = Theme.of(context).colorScheme.error;

    PopupMenuItem<VoidCallback> entry(
      IconData icon,
      String label,
      VoidCallback action, {
      Color? color,
    }) => PopupMenuItem(
      value: action,
      child: Row(
        spacing: 12,
        children: [
          Icon(icon, color: color),
          Flexible(
            child: Text(
              label,
              style: color == null ? null : TextStyle(color: color),
            ),
          ),
        ],
      ),
    );

    return FolderDeleter(
      confirm: showFolderDeleteDialogAndroid,
      onError: showErrorAndroid,
      builder: (context, delete) => PopupMenuButton<VoidCallback>(
        position: PopupMenuPosition.under,
        constraints: const BoxConstraints(minWidth: 200, maxWidth: 280),
        tooltip: l10n.itemMoreAction,
        onSelected: (action) => action(),
        itemBuilder: (_) => [
          if (onSelect case final onSelect?)
            entry(Icons.checklist, l10n.selectAction, onSelect),
          entry(
            Icons.edit_outlined,
            l10n.folderRenameAction,
            () => unawaited(
              showFolderNameDialogAndroid(context, folder: folder),
            ),
          ),
          entry(Icons.drive_file_move_outlined, l10n.itemMoveAction, onMove),
          entry(
            Icons.delete_outlined,
            l10n.folderDeleteAction,
            () => unawaited(delete(folder)),
            color: error,
          ),
        ],
      ),
    );
  }
}

class _Contents extends StatelessWidget {
  const _Contents({required this.viewModel, required this.folder});

  final FolderViewModel viewModel;
  final Folder folder;

  @override
  Widget build(BuildContext context) {
    final header = _Header(folder: folder, parentPath: viewModel.parentPath);
    if (viewModel.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: header,
          ),
          const Expanded(child: _EmptyFolder()),
        ],
      );
    }
    return ListView(
      // The last row can be scrolled out from under the button.
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
      children: [
        header,
        EntryListAndroid(
          folders: viewModel.folders,
          items: viewModel.items,
          itemsTitle: context.l10n.vaultItems,
          subfolderCount: viewModel.subfolderCount,
          selection: viewModel.selection,
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.folder, required this.parentPath});

  final Folder folder;
  final List<String> parentPath;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Semantics(
            header: true,
            child: Text(
              folder.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.headlineSmall,
            ),
          ),
          if (parentPath.isNotEmpty)
            Text(
              parentPath.join(' › '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyFolder extends StatelessWidget {
  const _EmptyFolder();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    return CenteredScrollView(
      padding: const EdgeInsets.fromLTRB(40, 24, 40, 88),
      child: Column(
        children: [
          Icon(Icons.folder_outlined, size: 48, color: colors.primary),
          const SizedBox(height: 16),
          Text(
            l10n.folderEmptyTitle,
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.folderEmptyText,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
