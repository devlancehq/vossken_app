import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../domain/models/folder/folder.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../../utils/result.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/ios/bar_button_ios.dart';
import '../../../core/ui/ios/error_dialog_ios.dart';
import '../../../core/ui/ios/menu_button_ios.dart';
import '../../../core/ui/retry_view.dart';
import '../../../selection/widgets/ios/selection_bars_ios.dart';
import '../../../selection/widgets/selection_actions.dart';
import '../../../vault/widgets/ios/create_menu_ios.dart';
import '../../../vault/widgets/ios/entry_list_ios.dart';
import '../../view_models/folder_viewmodel.dart';
import '../folder_deleter.dart';
import 'folder_delete_dialog_ios.dart';
import 'folder_name_dialog_ios.dart';

class FolderScreenIos extends StatelessWidget {
  const FolderScreenIos({
    super.key,
    required this.viewModel,
    required this.actions,
    this.openedFrom,
  });

  final FolderViewModel viewModel;
  final SelectionActionsState actions;

  /// Title of the page before this one, if it isn't the folder around it.
  final String? openedFrom;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final folder = viewModel.folder;
    final parentPath = viewModel.parentPath;
    final error = switch (viewModel.load.result) {
      Error(:final error) => error,
      _ => null,
    };

    final selection = viewModel.selection;
    return SelectionToolbarIos(
      selection: selection,
      actions: actions,
      child: CupertinoPageScaffold(
        backgroundColor: CupertinoColors.systemGroupedBackground,
        child: CustomScrollView(
          slivers: [
            CupertinoSliverNavigationBar(
              largeTitle: Text(
                folder?.name ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              // The tabs would fight over one shared transition.
              transitionBetweenRoutes: false,
              padding: selection.isActive
                  ? EdgeInsetsDirectional.zero
                  : const EdgeInsetsDirectional.only(end: 8),
              middle: selection.isActive
                  ? Text(l10n.selectionCount(selection.count))
                  : null,
              leading: selection.isActive
                  ? SelectAllButtonIos(selection: selection)
                  : CupertinoNavigationBarBackButton(
                      previousPageTitle:
                          openedFrom ??
                          (parentPath.isEmpty
                              ? l10n.vaultTitle
                              : parentPath.last),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
              trailing: selection.isActive
                  ? TextBarButtonIos(
                      label: l10n.cancelAction,
                      onPressed: selection.stop,
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        BarButtonIos(
                          icon: CupertinoIcons.search,
                          label: l10n.searchAction,
                          onPressed: () => unawaited(
                            context.push(Routes.search(viewModel.folderId)),
                          ),
                        ),
                        if (error == null && folder != null) ...[
                          _Menu(
                            folder: folder,
                            onSelect: viewModel.isEmpty
                                ? null
                                : selection.start,
                            onMove: () => unawaited(actions.move(folder.id)),
                          ),
                          CreateMenuIos(
                            folderId: folder.id,
                            folderPath: [...parentPath, folder.name],
                          ),
                        ],
                      ],
                    ),
            ),
            if (error != null)
              SliverFillRemaining(
                child: SafeArea(
                  top: false,
                  child: RetryView(
                    error: error,
                    onRetry: viewModel.load.execute,
                  ),
                ),
              )
            else if (folder != null) ...[
              if (parentPath.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      parentPath.join(' › '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: CupertinoTheme.of(context).textTheme.subheadline
                          .copyWith(
                            color: IosTheme.supportingText.resolveFrom(
                              context,
                            ),
                          ),
                    ),
                  ),
                ),
              if (viewModel.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: SafeArea(top: false, child: _EmptyFolder()),
                )
              else
                SliverSafeArea(
                  top: false,
                  sliver: SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    sliver: SliverToBoxAdapter(
                      child: EntryListIos(
                        folders: viewModel.folders,
                        items: viewModel.items,
                        itemsTitle: l10n.vaultItems,
                        subfolderCount: viewModel.subfolderCount,
                        selection: selection,
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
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
    return FolderDeleter(
      confirm: showFolderDeleteDialogIos,
      onError: showErrorIos,
      builder: (context, delete) => MenuButtonIos(
        icon: CupertinoIcons.ellipsis,
        label: l10n.itemMoreAction,
        children: [
          if (onSelect != null)
            CupertinoMenuItem(
              trailing: const Icon(CupertinoIcons.checkmark_circle),
              onPressed: onSelect,
              child: Text(l10n.selectAction),
            ),
          CupertinoMenuItem(
            trailing: const Icon(CupertinoIcons.pencil),
            onPressed: () => unawaited(
              showFolderNameDialogIos(context, folder: folder),
            ),
            child: Text(l10n.folderRenameAction),
          ),
          CupertinoMenuItem(
            trailing: const Icon(CupertinoIcons.folder),
            onPressed: onMove,
            child: Text(l10n.itemMoveAction),
          ),
          CupertinoMenuItem(
            isDestructiveAction: true,
            trailing: const Icon(CupertinoIcons.trash),
            onPressed: () => unawaited(delete(folder)),
            child: Text(l10n.folderDeleteAction),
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
    final theme = CupertinoTheme.of(context);
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(CupertinoIcons.folder, size: 48, color: theme.primaryColor),
          const SizedBox(height: 16),
          Text(
            l10n.folderEmptyTitle,
            style: theme.textTheme.title3,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.folderEmptyTextIos,
            style: theme.textTheme.subheadline.copyWith(
              color: CupertinoColors.secondaryLabel.resolveFrom(context),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
