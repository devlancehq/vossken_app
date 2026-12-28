import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../domain/models/item/item_sort.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../../utils/result.dart';
import '../../../core/item_icons.dart';
import '../../../core/item_letters.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/centered_scroll_view.dart';
import '../../../core/ui/ios/bar_button_ios.dart';
import '../../../core/ui/ios/icon_list_tile_ios.dart';
import '../../../core/ui/ios/menu_button_ios.dart';
import '../../../core/ui/ios/sliver_list_section_ios.dart';
import '../../../core/ui/retry_view.dart';
import '../../../selection/widgets/ios/selection_bars_ios.dart';
import '../../../selection/widgets/selection_actions.dart';
import '../../../vault/widgets/ios/create_menu_ios.dart';
import '../../../vault/widgets/vault_text.dart';
import '../../view_models/all_items_viewmodel.dart';
import '../item_sort_text.dart';

class AllItemsScreenIos extends StatelessWidget {
  const AllItemsScreenIos({
    super.key,
    required this.viewModel,
    required this.actions,
  });

  final AllItemsViewModel viewModel;
  final SelectionActionsState actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = switch (viewModel.load.result) {
      Error(:final error) => error,
      _ => null,
    };
    final showsContent = error == null && viewModel.loaded;
    final selection = viewModel.selection;
    return SelectionToolbarIos(
      selection: selection,
      actions: actions,
      child: CupertinoPageScaffold(
        backgroundColor: CupertinoColors.systemGroupedBackground,
        navigationBar: CupertinoNavigationBar(
          // The tabs would fight over one shared transition.
          transitionBetweenRoutes: false,
          padding: selection.isActive
              ? EdgeInsetsDirectional.zero
              : const EdgeInsetsDirectional.only(end: 8),
          leading: selection.isActive
              ? SelectAllButtonIos(selection: selection)
              : CupertinoNavigationBarBackButton(
                  previousPageTitle: l10n.vaultTitle,
                  onPressed: () => Navigator.of(context).pop(),
                ),
          middle: Text(
            selection.isActive
                ? l10n.selectionCount(selection.count)
                : l10n.allItemsTitle,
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
                      onPressed: () =>
                          unawaited(context.push(Routes.search())),
                    ),
                    if (showsContent) ...[
                      if (viewModel.entries.isNotEmpty)
                        _SortMenu(viewModel: viewModel),
                      const CreateMenuIos(),
                    ],
                  ],
                ),
        ),
        child: error != null
            ? SafeArea(
                child: RetryView(
                  error: error,
                  onRetry: viewModel.load.execute,
                ),
              )
            : !viewModel.loaded
            ? const SizedBox.expand()
            : viewModel.entries.isEmpty
            ? const SafeArea(child: _NoItems())
            : _List(viewModel: viewModel),
      ),
    );
  }
}

class _SortMenu extends StatelessWidget {
  const _SortMenu({required this.viewModel});

  final AllItemsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MenuButtonIos(
      icon: CupertinoIcons.arrow_up_arrow_down,
      label: l10n.sortAction,
      children: [
        for (final sort in ItemSort.values)
          CupertinoMenuItem(
            trailing: sort == viewModel.sort
                ? Icon(
                    CupertinoIcons.checkmark,
                    semanticLabel: l10n.sortSelected,
                  )
                : null,
            onPressed: () => unawaited(viewModel.setSort(sort)),
            child: Text(sort.label(l10n)),
          ),
      ],
    );
  }
}

class _List extends StatelessWidget {
  const _List({required this.viewModel});

  final AllItemsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entries = viewModel.entries;
    final selection = viewModel.selection;
    final isSelecting = selection.isActive;
    return CustomScrollView(
      // Another order starts at the top.
      key: ValueKey(viewModel.sort),
      slivers: [
        SliverSafeArea(
          bottom: false,
          sliver: SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(32, 12, 32, 14),
              child: Text(
                l10n.allItemsCount(entries.length),
                style: CupertinoTheme.of(context).textTheme.subheadline
                    .copyWith(
                      color: IosTheme.supportingText.resolveFrom(context),
                    ),
              ),
            ),
          ),
        ),
        SliverSafeArea(
          top: false,
          sliver: SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            sliver: SliverListSectionIos(
              itemCount: entries.length,
              checkable: isSelecting,
              itemBuilder: (context, index) {
                final entry = entries[index];
                final item = entry.item;
                return IconListTileIos(
                  key: ValueKey(item.id),
                  icon: item.icon.ios,
                  letters: itemLetters(item.name),
                  circled: true,
                  title: item.title(l10n),
                  subtitle: item.details(l10n),
                  subtitleLines: 1,
                  folderPath: entry.folderPath,
                  checked: isSelecting ? selection.contains(item.id) : null,
                  onTap: isSelecting
                      ? () => selection.toggle(item.id)
                      : () => unawaited(
                          context.push(
                            Routes.item(item.id),
                            extra: l10n.allItemsTitle,
                          ),
                        ),
                  onLongPress: () => selection.start(item.id),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _NoItems extends StatelessWidget {
  const _NoItems();

  @override
  Widget build(BuildContext context) {
    final theme = CupertinoTheme.of(context);
    final l10n = context.l10n;
    return CenteredScrollView(
      child: Column(
        children: [
          Icon(CupertinoIcons.tray_full, size: 48, color: theme.primaryColor),
          const SizedBox(height: 16),
          Text(
            l10n.allItemsEmptyTitle,
            style: theme.textTheme.title3,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.vaultEmptyTextIos,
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
