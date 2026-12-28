import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../../../../domain/models/conflict/item_conflict.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/item_icons.dart';
import '../../../core/item_letters.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/ios/action_button_ios.dart';
import '../../../core/ui/ios/bottom_bar_ios.dart';
import '../../../core/ui/ios/icon_list_tile_ios.dart';
import '../../../core/ui/ios/titled_list_ios.dart';
import '../../../core/ui/retry_view.dart';
import '../../view_models/conflicts_viewmodel.dart';
import '../conflicts_text.dart';
import '../conflicts_view.dart';
import 'sync_steps_ios.dart';

class ConflictsScreenIos extends StatelessWidget {
  const ConflictsScreenIos({super.key, required this.viewModel});

  final ConflictsViewModel viewModel;

  @override
  Widget build(BuildContext context) => ConflictsView(
    viewModel: viewModel,
    onMessage: (_, _) => unawaited(HapticFeedback.lightImpact()),
    builder: (context, view) {
      final l10n = context.l10n;
      return CupertinoPageScaffold(
        backgroundColor: CupertinoColors.systemGroupedBackground,
        navigationBar: CupertinoNavigationBar(
          transitionBetweenRoutes: false,
          leading: CupertinoNavigationBarBackButton(
            previousPageTitle: l10n.backAction,
            onPressed: () => Navigator.of(context).pop(),
          ),
          middle: Text(l10n.conflictsTitle),
        ),
        child: switch ((viewModel.conflicts, viewModel.problem)) {
          ([], _) => _Done(viewModel.outcomes),
          (final conflicts?, _) => SafeArea(
            child: _Conflicts(view, conflicts),
          ),
          (null, final problem?) => SafeArea(
            child: RetryView(error: problem, onRetry: view.retry),
          ),
          (null, null) => const Center(child: CupertinoActivityIndicator()),
        },
      );
    },
  );
}

class _Conflicts extends StatelessWidget {
  const _Conflicts(this.view, this.conflicts);

  final ConflictsViewState view;
  final List<ItemConflict> conflicts;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 24,
        children: [
          SyncLeadIos(l10n.conflictsLead),
          TitledListIos(
            title: l10n.conflictsCount(conflicts.length),
            dividerInset: IconListTileIos.additionalDividerMargin,
            children: [
              for (final conflict in conflicts)
                IconListTileIos(
                  key: ValueKey(conflict.copy.id),
                  icon: conflict.item.icon.ios,
                  circled: true,
                  letters: itemLetters(conflict.item.name),
                  title: conflict.item.title(l10n),
                  subtitle: conflict.details(context),
                  onTap: view.open(conflict),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Done extends StatelessWidget {
  const _Done(this.outcomes);

  final List<ConflictOutcome> outcomes;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = CupertinoTheme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  Semantics(
                    header: true,
                    liveRegion: true,
                    child: Text(
                      l10n.conflictsDone,
                      style: theme.title2.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SyncLeadIos(
                    outcomes.isEmpty
                        ? l10n.conflictsNone
                        : l10n.conflictsDoneText,
                  ),
                  if (outcomes.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: CupertinoListSection.insetGrouped(
                        margin: EdgeInsets.zero,
                        topMargin: 0,
                        children: [
                          for (final outcome in outcomes)
                            CupertinoListTile(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              leading: Icon(
                                CupertinoIcons.checkmark_circle,
                                color: context.vosskenIos.success,
                              ),
                              title: Text(outcome.text(l10n), maxLines: 4),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        BottomBarIos(
          child: ActionButtonIos(
            label: l10n.doneAction,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ],
    );
  }
}
