import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../../utils/result.dart';
import '../../../all_items/view_models/all_items_viewmodel.dart';
import '../../../all_items/widgets/desktop/all_items_pane_desktop.dart';
import '../../../core/item_icons.dart';
import '../../../core/item_letters.dart';
import '../../../core/themes/desktop_theme.dart';
import '../../../core/ui/centered_scroll_view.dart';
import '../../../core/ui/desktop/notice_desktop.dart';
import '../../../core/ui/retry_view.dart';
import '../../../core/ui/vossken_logo.dart';
import '../../../folder/widgets/desktop/folder_menu_desktop.dart';
import '../../../folder/widgets/desktop/folder_name_dialog_desktop.dart';
import '../../../item_details/view_models/item_details_viewmodel.dart';
import '../../../item_details/widgets/desktop/item_details_pane_desktop.dart';
import '../../../item_edit/view_models/item_edit_viewmodel.dart';
import '../../../item_edit/widgets/desktop/item_edit_pane_desktop.dart';
import '../../../item_edit/widgets/item_edit_form.dart';
import '../../../selection/view_models/selection.dart';
import '../../../selection/widgets/desktop/selectable_entry_desktop.dart';
import '../../../selection/widgets/desktop/selection_pane_desktop.dart';
import '../../../selection/widgets/selection_actions.dart';
import '../../../sync/widgets/desktop/conflicts_dialog_desktop.dart';
import '../../../sync/widgets/desktop/sync_notice_desktop.dart';
import '../../view_models/vault_viewmodel.dart';
import '../vault_text.dart';
import 'entry_row_desktop.dart';
import 'new_menu_desktop.dart';

/// The open folder's list, next to the details when there is room for both.
class VaultScreenDesktop extends StatefulWidget {
  const VaultScreenDesktop({super.key, required this.viewModel});

  final VaultViewModel viewModel;

  @override
  State<VaultScreenDesktop> createState() => _VaultScreenDesktopState();
}

class _VaultScreenDesktopState extends State<VaultScreenDesktop> {
  static const _listWidth = 360.0;
  static const _minDetailsWidth = 300.0;
  static const _minEditorWidth = 440.0;

  /// Keeps what was typed when the window gets narrower or wider.
  final _editorKey = GlobalKey();
  final _formKey = GlobalKey<ItemEditFormState>();

  bool _isAsking = false;

  VaultViewModel get viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    viewModel.addListener(_onChange);
  }

  @override
  void dispose() {
    viewModel.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    if (viewModel.wantsToLeaveEditor && !_isAsking) unawaited(_leaveEditor());
  }

  Future<void> _leaveEditor() async {
    _isAsking = true;
    await _formKey.currentState?.cancel();
    _isAsking = false;
    if (mounted) viewModel.keepEditor();
  }

  void _onMoved(List<String> ids) {
    // It is no longer in the list.
    if (!viewModel.showsAllItems) _onDeleted(ids);
  }

  void _onDeleted(List<String> ids) {
    if (ids.contains(viewModel.openItemId)) viewModel.closeItem();
  }

  void _openMoved(String? folderId) {
    if (!viewModel.isEditing) viewModel.openFolder(folderId);
  }

  @override
  Widget build(BuildContext context) => SelectionActions(
    onMoved: _onMoved,
    onDeleted: _onDeleted,
    onOpen: (folderId, _) => _openMoved(folderId),
    builder: _lists,
  );

  Widget _lists(BuildContext context, SelectionActionsState actions) {
    if (!viewModel.showsAllItems) return _panes(context, actions, null);
    return ChangeNotifierProvider(
      create: (context) => AllItemsViewModel(
        itemRepository: context.read(),
        folderRepository: context.read(),
        settingsRepository: context.read(),
        selection: viewModel.allItemsSelection,
      ),
      builder: (context, _) => _panes(context, actions, context.watch()),
    );
  }

  /// [allItems] is null when a folder is open.
  Widget _panes(
    BuildContext context,
    SelectionActionsState actions,
    AllItemsViewModel? allItems,
  ) {
    final selection = viewModel.selection;
    return ListenableBuilder(
      listenable: selection,
      builder: (context, _) => _content(context, actions, allItems, selection),
    );
  }

  Widget _content(
    BuildContext context,
    SelectionActionsState actions,
    AllItemsViewModel? allItems,
    Selection selection,
  ) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final isEditing = viewModel.isEditing;
    // Doesn't take away an item that is being added or changed.
    if (viewModel.load.result case Error(:final error) when !isEditing) {
      return RetryView(error: error, onRetry: viewModel.load.execute);
    }
    if (!viewModel.loaded) return const SizedBox.expand();

    final openId = viewModel.openItemId;
    final list = allItems == null
        ? _ListPane(
            viewModel: viewModel,
            actions: actions,
            onOpenItem: viewModel.openListedItem,
          )
        : AllItemsPaneDesktop(
            viewModel: allItems,
            actions: actions,
            openItemId: viewModel.addingItem ? null : openId,
            onOpenItem: viewModel.openListedItem,
            onNewItem: isEditing ? null : viewModel.startNewItem,
          );
    final openItem = openId == null || allItems == null
        ? viewModel.openItemSummary
        : allItems.summaryOf(openId);
    final editor = isEditing
        ? _ItemEditor(
            key: _editorKey,
            formKey: _formKey,
            viewModel: viewModel,
          )
        : null;
    return LayoutBuilder(
      builder: (context, constraints) {
        final minWidth = isEditing ? _minEditorWidth : _minDetailsWidth;
        final isNarrow = constraints.maxWidth < _listWidth + minWidth;
        final details =
            editor ??
            (openId == null
                ? null
                : _OpenItem(
                    // Keeps what is shown when the window gets narrower or
                    // wider.
                    key: GlobalObjectKey(openId),
                    itemId: openId,
                    changedAt: openItem?.modifiedAt,
                    viewModel: viewModel,
                    onMove: () => unawaited(actions.move(openId)),
                    showsBack: isNarrow,
                  ));
        final isSelecting = !isEditing && selection.isActive;
        // The selection can only be changed in the list.
        if (isNarrow) return isSelecting ? list : details ?? list;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: _listWidth,
              decoration: BoxDecoration(
                border: BorderDirectional(
                  end: BorderSide(color: colors.border),
                ),
              ),
              child: list,
            ),
            Expanded(
              child: isSelecting
                  ? SelectionPaneDesktop(
                      selection: selection,
                      actions: actions,
                      folderName: allItems == null
                          ? viewModel.folder?.name ?? context.l10n.vaultTitle
                          : null,
                    )
                  : details ??
                        (viewModel.isEmpty
                            ? const _EmptyVault()
                            : CenteredScrollView(
                                child: Text(
                                  context.l10n.vaultSelectItem,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.muted,
                                ),
                              )),
            ),
          ],
        );
      },
    );
  }
}

class _OpenItem extends StatelessWidget {
  const _OpenItem({
    super.key,
    required this.itemId,
    required this.changedAt,
    required this.viewModel,
    required this.onMove,
    required this.showsBack,
  });

  final String itemId;
  final DateTime? changedAt;
  final VaultViewModel viewModel;
  final VoidCallback onMove;
  final bool showsBack;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ItemDetailsViewModel(
        itemId: itemId,
        itemRepository: context.read(),
        folderRepository: context.read(),
        itemCopyUseCase: context.read(),
        keyFileRepository: context.read(),
        linkRepository: context.read(),
        screenProtectionRepository: context.read(),
        sessionRepository: context.read(),
        autoLockRepository: context.read(),
        credentialsRepository: context.read(),
      ),
      builder: (context, _) => ItemDetailsPaneDesktop(
        viewModel: context.read(),
        changedAt: changedAt,
        showsBack: showsBack,
        onOpenItem: viewModel.openItem,
        onEdit: () => viewModel.startEditItem(itemId),
        onMove: onMove,
        onClose: viewModel.closeItem,
      ),
    );
  }
}

class _ItemEditor extends StatelessWidget {
  const _ItemEditor({
    super.key,
    required this.formKey,
    required this.viewModel,
  });

  final GlobalKey<ItemEditFormState> formKey;
  final VaultViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ItemEditViewModel(
        itemRepository: context.read(),
        folderRepository: context.read(),
        autoLockRepository: context.read(),
        screenProtectionRepository: context.read(),
        credentialsRepository: context.read(),
        itemId: viewModel.editingItemId,
        folderId: viewModel.addingItem ? viewModel.folder?.id : null,
      ),
      builder: (context, _) => ItemEditPaneDesktop(
        formKey: formKey,
        viewModel: context.read(),
        onClose: viewModel.closeEditor,
        onSaved: (id) => viewModel
          ..openItem(id)
          ..closeEditor(),
      ),
    );
  }
}

class _ListPane extends StatelessWidget {
  const _ListPane({
    required this.viewModel,
    required this.actions,
    required this.onOpenItem,
  });

  final VaultViewModel viewModel;
  final SelectionActionsState actions;
  final void Function(String id) onOpenItem;

  Widget _entry({
    required String id,
    required VoidCallback onOpen,
    required Widget Function(
      BuildContext context, {
      required bool checked,
      required VoidCallback onPressed,
    })
    builder,
  }) => SelectableEntryDesktop(
    key: ValueKey(id),
    id: id,
    openId: viewModel.openItemId,
    selection: viewModel.selection,
    actions: actions,
    enabled: !viewModel.isEditing,
    onOpen: onOpen,
    builder: builder,
  );

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final caption = DesktopTheme.captionStyle(context);
    final folders = viewModel.folders;
    final items = viewModel.items;
    final folder = viewModel.folder;
    final isBare = folders.isEmpty && items.isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        folder?.name ?? l10n.vaultTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.h3.copyWith(
                          color: colors.foreground,
                        ),
                      ),
                    ),
                  ),
                  if (folder != null)
                    FolderMenuDesktop(
                      folder: folder,
                      canChange: !viewModel.isEditing,
                      onMove: () => unawaited(actions.move(folder.id)),
                    ),
                  NewMenuDesktop(
                    quiet: viewModel.isEditing,
                    onNewItem: viewModel.isEditing
                        ? null
                        : viewModel.startNewItem,
                    onNewFolder: () => unawaited(
                      showFolderNameDialogDesktop(
                        context,
                        parentId: folder?.id,
                        parentPath: [
                          ...viewModel.parentPath,
                          ?folder?.name,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                isBare
                    ? l10n.vaultNoItems
                    : contentsText(
                        l10n,
                        folders: folders.length,
                        items: items.length,
                      ),
                style: caption,
              ),
            ],
          ),
        ),
        Expanded(
          child: CustomScrollView(
            slivers: [
              if (viewModel.damagedCount > 0)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                  sliver: SliverToBoxAdapter(
                    child: NoticeDesktop(
                      message: l10n.vaultDamaged(viewModel.damagedCount),
                      onDismiss: viewModel.dismissDamaged,
                    ),
                  ),
                ),
              if (viewModel.conflictCount > 0)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                  sliver: SliverToBoxAdapter(
                    child: NoticeDesktop(
                      message: l10n.conflictsNotice(viewModel.conflictCount),
                      actions: [
                        ShadButton.outline(
                          size: ShadButtonSize.sm,
                          onPressed: () =>
                              unawaited(showConflictsDialogDesktop(context)),
                          child: Text(l10n.syncNoticeReview),
                        ),
                      ],
                    ),
                  ),
                ),
              if (viewModel.syncNotice case final notice?)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                  sliver: SliverToBoxAdapter(
                    child: SyncNoticeDesktop(
                      notice,
                      newDevices: viewModel.newDevices,
                      onDismiss: viewModel.dismissNewDevices,
                    ),
                  ),
                ),
              if (folders.isNotEmpty) ...[
                SliverToBoxAdapter(child: _Label(l10n.vaultFolders)),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  sliver: SliverList.builder(
                    itemCount: folders.length,
                    itemBuilder: (context, index) {
                      final folder = folders[index];
                      return _entry(
                        id: folder.id,
                        onOpen: () => viewModel.openFolder(folder.id),
                        builder:
                            (
                              context, {
                              required checked,
                              required onPressed,
                            }) => EntryRowDesktop(
                              icon: LucideIcons.folder,
                              title: folder.name,
                              subtitle: contentsText(
                                l10n,
                                folders: viewModel.subfolderCount(folder.id),
                                items: folder.items,
                              ),
                              checked: checked,
                              onPressed: onPressed,
                            ),
                      );
                    },
                  ),
                ),
              ],
              if (items.isNotEmpty) ...[
                SliverToBoxAdapter(child: _Label(l10n.vaultItems)),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  sliver: SliverList.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return _entry(
                        id: item.id,
                        onOpen: () => onOpenItem(item.id),
                        builder:
                            (
                              context, {
                              required checked,
                              required onPressed,
                            }) => EntryRowDesktop(
                              icon: item.icon.desktop,
                              letters: itemLetters(item.name),
                              title: item.title(l10n),
                              subtitle: item.details(l10n),
                              selected:
                                  item.id == viewModel.openItemId &&
                                  !viewModel.addingItem &&
                                  !viewModel.selection.isActive,
                              checked: checked,
                              onPressed: onPressed,
                            ),
                      );
                    },
                  ),
                ),
              ],
              const SliverPadding(padding: EdgeInsets.only(bottom: 12)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 6),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: DesktopTheme.captionStyle(
            context,
          ).copyWith(fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}

class _EmptyVault extends StatelessWidget {
  const _EmptyVault();

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final l10n = context.l10n;
    return CenteredScrollView(
      child: Column(
        children: [
          const VosskenLogo(height: 72),
          const SizedBox(height: 16),
          Text(
            l10n.vaultEmptyTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.h3.copyWith(
              color: theme.colorScheme.foreground,
            ),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Text(
              l10n.vaultEmptyTextDesktop,
              textAlign: TextAlign.center,
              style: theme.textTheme.muted,
            ),
          ),
          const SizedBox(height: 20),
          ShadButton.outline(
            leading: const Icon(LucideIcons.import, size: 16),
            onPressed: () => context.go(Routes.importForeign),
            child: Flexible(
              child: Text(
                l10n.foreignImportTitle,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
