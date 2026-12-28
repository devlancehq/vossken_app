import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../../utils/result.dart';
import '../../../core/item_icons.dart';
import '../../../core/item_letters.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../../core/ui/centered_scroll_view.dart';
import '../../../core/ui/retry_view.dart';
import '../../../selection/widgets/android/selection_app_bar_android.dart';
import '../../../selection/widgets/selection_actions.dart';
import '../../../vault/widgets/android/entry_list_android.dart';
import '../../../vault/widgets/android/new_button_android.dart';
import '../../../vault/widgets/vault_text.dart';
import '../../view_models/all_items_viewmodel.dart';
import 'sort_sheet_android.dart';

class AllItemsScreenAndroid extends StatelessWidget {
  const AllItemsScreenAndroid({
    super.key,
    required this.viewModel,
    required this.actions,
  });

  final AllItemsViewModel viewModel;
  final SelectionActionsState actions;

  Future<void> _sort(BuildContext context) async {
    final sort = await showSortSheetAndroid(context, current: viewModel.sort);
    if (sort != null) await viewModel.setSort(sort);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = switch (viewModel.load.result) {
      Error(:final error) => error,
      _ => null,
    };
    final showsContent = error == null && viewModel.loaded;
    final selection = viewModel.selection;
    return Scaffold(
      appBar: selection.isActive
          ? SelectionAppBarAndroid(selection: selection, actions: actions)
          : AppBar(
              title: Text(l10n.allItemsTitle),
              actionsPadding: const EdgeInsetsDirectional.only(end: 4),
              actions: [
                IconButton(
                  onPressed: () => unawaited(context.push(Routes.search())),
                  tooltip: l10n.searchAction,
                  icon: const Icon(Icons.search),
                ),
                if (showsContent && viewModel.entries.isNotEmpty)
                  IconButton(
                    onPressed: () => unawaited(_sort(context)),
                    tooltip: l10n.sortAction,
                    icon: const Icon(Icons.sort),
                  ),
              ],
            ),
      floatingActionButton: showsContent && !selection.isActive
          ? const NewButtonAndroid()
          : null,
      body: error != null
          ? RetryView(error: error, onRetry: viewModel.load.execute)
          : !viewModel.loaded
          ? null
          : viewModel.entries.isEmpty
          ? const _NoItems()
          : _List(viewModel: viewModel),
    );
  }
}

class _List extends StatelessWidget {
  const _List({required this.viewModel});

  final AllItemsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final entries = viewModel.entries;
    return CustomScrollView(
      // Another order starts at the top.
      key: ValueKey(viewModel.sort),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(32, 4, 32, 16),
            child: Text(
              l10n.allItemsCount(entries.length),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        SliverPadding(
          // The last row can be scrolled out from under the button.
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
          sliver: SliverGroupedList(
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entry = entries[index];
              final item = entry.item;
              return EntryRowAndroid(
                key: ValueKey(item.id),
                icon: GroupedListIcon(
                  item.icon.android,
                  letters: itemLetters(item.name),
                ),
                title: item.title(l10n),
                subtitle: item.details(l10n),
                folderPath: entry.folderPath,
                selection: viewModel.selection,
                id: item.id,
                onTap: () => unawaited(context.push(Routes.item(item.id))),
              );
            },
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    return CenteredScrollView(
      padding: const EdgeInsets.fromLTRB(40, 24, 40, 88),
      child: Column(
        children: [
          Icon(Icons.inventory_2_outlined, size: 48, color: colors.primary),
          const SizedBox(height: 16),
          Text(
            l10n.allItemsEmptyTitle,
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.vaultEmptyText,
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
