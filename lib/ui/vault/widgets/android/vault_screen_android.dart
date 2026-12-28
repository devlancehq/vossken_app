import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../../utils/result.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../../core/ui/centered_scroll_view.dart';
import '../../../core/ui/notice_card.dart';
import '../../../core/ui/retry_view.dart';
import '../../../core/ui/vossken_logo.dart';
import '../../../selection/widgets/android/selection_app_bar_android.dart';
import '../../../selection/widgets/selection_actions.dart';
import '../../../sync/widgets/android/sync_notice_android.dart';
import '../../view_models/vault_viewmodel.dart';
import 'entry_list_android.dart';
import 'new_button_android.dart';

class VaultScreenAndroid extends StatelessWidget {
  const VaultScreenAndroid({
    super.key,
    required this.viewModel,
    required this.actions,
  });

  final VaultViewModel viewModel;
  final SelectionActionsState actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = switch (viewModel.load.result) {
      Error(:final error) => error,
      _ => null,
    };

    final selection = viewModel.selection;
    return Scaffold(
      appBar: selection.isActive
          ? SelectionAppBarAndroid(selection: selection, actions: actions)
          : AppBar(
              title: Text(l10n.vaultTitle),
              actionsPadding: const EdgeInsetsDirectional.only(end: 4),
              actions: [
                IconButton(
                  onPressed: () => unawaited(context.push(Routes.search())),
                  tooltip: l10n.searchAction,
                  icon: const Icon(Icons.search),
                ),
              ],
            ),
      floatingActionButton:
          error != null || !viewModel.loaded || selection.isActive
          ? null
          : const NewButtonAndroid(),
      body: error != null
          ? RetryView(error: error, onRetry: viewModel.load.execute)
          : !viewModel.loaded
          ? null
          : viewModel.isEmpty && !viewModel.hasNotice
          ? const _EmptyVault()
          : _VaultList(viewModel: viewModel),
    );
  }
}

class _VaultList extends StatelessWidget {
  const _VaultList({required this.viewModel});

  final VaultViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;

    return ListView(
      // The last row can be scrolled out from under the button.
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      children: [
        if (viewModel.damagedCount > 0) ...[
          NoticeCard(
            icon: const GroupedListIcon(Icons.warning_amber_rounded),
            message: l10n.vaultDamaged(viewModel.damagedCount),
            textStyle: theme.textTheme.bodyMedium!,
            color: colors.surfaceContainerHigh,
            borderRadius: 16,
            actions: [
              TextButton(
                onPressed: viewModel.dismissDamaged,
                child: Text(l10n.dismissAction),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        if (viewModel.conflictCount > 0) ...[
          NoticeCard(
            icon: const GroupedListIcon(Icons.call_split),
            message: l10n.conflictsNotice(viewModel.conflictCount),
            textStyle: theme.textTheme.bodyMedium!,
            color: colors.surfaceContainerHigh,
            borderRadius: 16,
            actions: [
              TextButton(
                onPressed: () => unawaited(context.push(Routes.conflicts)),
                child: Text(l10n.syncNoticeReview),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        if (viewModel.syncNotice case final notice?) ...[
          SyncNoticeAndroid(
            notice,
            newDevices: viewModel.newDevices,
            onDismiss: viewModel.dismissNewDevices,
          ),
          const SizedBox(height: 8),
        ],
        GroupedList(
          children: [
            EntryRowAndroid(
              icon: GroupedListIcon(
                Icons.inventory_2_outlined,
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
              ),
              title: l10n.allItemsTitle,
              subtitle: l10n.itemCount(viewModel.totalItems),
              // Can't be selected itself.
              onTap: viewModel.selection.isActive
                  ? null
                  : () => unawaited(context.push(Routes.allItems)),
            ),
          ],
        ),
        EntryListAndroid(
          folders: viewModel.folders,
          items: viewModel.items,
          itemsTitle: l10n.vaultNotInFolder,
          subfolderCount: viewModel.subfolderCount,
          selection: viewModel.selection,
        ),
      ],
    );
  }
}

class _EmptyVault extends StatelessWidget {
  const _EmptyVault();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final l10n = context.l10n;
    return CenteredScrollView(
      padding: const EdgeInsets.fromLTRB(40, 24, 40, 88),
      child: Column(
        children: [
          const VosskenLogo(height: 72),
          const SizedBox(height: 16),
          Text(
            l10n.vaultEmptyTitle,
            style: text.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.vaultEmptyText,
            style: text.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          OutlinedButton.icon(
            onPressed: () => unawaited(context.push(Routes.importForeign)),
            icon: const Icon(Icons.move_to_inbox_outlined),
            label: Text(l10n.foreignImportTitle),
          ),
        ],
      ),
    );
  }
}
