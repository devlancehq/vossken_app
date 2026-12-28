import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../../utils/result.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/ios/bar_button_ios.dart';
import '../../../core/ui/ios/icon_list_tile_ios.dart';
import '../../../core/ui/ios/notice_card_ios.dart';
import '../../../core/ui/ios/small_button_ios.dart';
import '../../../core/ui/retry_view.dart';
import '../../../core/ui/vossken_logo.dart';
import '../../../selection/widgets/ios/selection_bars_ios.dart';
import '../../../selection/widgets/selection_actions.dart';
import '../../../sync/widgets/ios/sync_notice_ios.dart';
import '../../view_models/vault_viewmodel.dart';
import 'create_menu_ios.dart';
import 'entry_list_ios.dart';

class VaultScreenIos extends StatelessWidget {
  const VaultScreenIos({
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
    final showsContent = error == null && viewModel.loaded;

    final selection = viewModel.selection;
    return SelectionToolbarIos(
      selection: selection,
      actions: actions,
      child: CupertinoPageScaffold(
        backgroundColor: CupertinoColors.systemGroupedBackground,
        child: CustomScrollView(
          slivers: [
            CupertinoSliverNavigationBar(
              largeTitle: Text(l10n.vaultTitle),
              // The tabs would fight over one shared transition.
              transitionBetweenRoutes: false,
              padding: selection.isActive
                  ? EdgeInsetsDirectional.zero
                  : const EdgeInsetsDirectional.only(end: 8),
              leading: selection.isActive
                  ? SelectAllButtonIos(selection: selection)
                  : null,
              middle: selection.isActive
                  ? Text(l10n.selectionCount(selection.count))
                  : null,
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
                        if (showsContent) const CreateMenuIos(),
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
            else if (showsContent)
              viewModel.isEmpty && !viewModel.hasNotice
                  ? const SliverFillRemaining(
                      hasScrollBody: false,
                      child: SafeArea(top: false, child: _EmptyVault()),
                    )
                  : SliverSafeArea(
                      top: false,
                      sliver: SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        sliver: _VaultList(viewModel: viewModel),
                      ),
                    ),
          ],
        ),
      ),
    );
  }
}

class _VaultList extends StatelessWidget {
  const _VaultList({required this.viewModel});

  final VaultViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SliverList.list(
      children: [
        if (viewModel.damagedCount > 0) ...[
          NoticeCardIos(
            icon: CupertinoIcons.exclamationmark_triangle,
            message: l10n.vaultDamaged(viewModel.damagedCount),
            actions: [
              (label: l10n.dismissAction, onPressed: viewModel.dismissDamaged),
            ],
          ),
          const SizedBox(height: 16),
        ],
        if (viewModel.conflictCount > 0) ...[
          NoticeCardIos(
            icon: CupertinoIcons.arrow_branch,
            message: l10n.conflictsNotice(viewModel.conflictCount),
            actions: [
              (
                label: l10n.syncNoticeReview,
                onPressed: () => unawaited(context.push(Routes.conflicts)),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        if (viewModel.syncNotice case final notice?) ...[
          SyncNoticeIos(
            notice,
            newDevices: viewModel.newDevices,
            onDismiss: viewModel.dismissNewDevices,
          ),
          const SizedBox(height: 16),
        ],
        EntrySectionIos(
          children: [
            IconListTileIos(
              icon: CupertinoIcons.tray_full,
              title: l10n.allItemsTitle,
              subtitle: l10n.itemCount(viewModel.totalItems),
              // Can't be selected itself.
              faded: viewModel.selection.isActive,
              onTap: viewModel.selection.isActive
                  ? null
                  : () => unawaited(context.push(Routes.allItems)),
            ),
          ],
        ),
        EntryListIos(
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
    final text = CupertinoTheme.of(context).textTheme;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const VosskenLogo(height: 72),
          const SizedBox(height: 16),
          Text(
            l10n.vaultEmptyTitle,
            style: text.title3,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.vaultEmptyTextIos,
            style: text.subheadline.copyWith(
              color: CupertinoColors.secondaryLabel.resolveFrom(context),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          SmallButtonIos(
            icon: CupertinoIcons.tray_arrow_down,
            label: l10n.foreignImportTitle,
            onPressed: () => unawaited(context.push(Routes.importForeign)),
          ),
        ],
      ),
    );
  }
}
