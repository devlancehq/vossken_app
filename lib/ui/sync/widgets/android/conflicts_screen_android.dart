import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/conflict/item_conflict.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/item_icons.dart';
import '../../../core/item_letters.dart';
import '../../../core/themes/colors.dart';
import '../../../core/ui/android/bottom_button_android.dart';
import '../../../core/ui/android/error_snack_bar_android.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../../core/ui/android/titled_list_android.dart';
import '../../../core/ui/retry_view.dart';
import '../../view_models/conflicts_viewmodel.dart';
import '../conflicts_text.dart';
import '../conflicts_view.dart';
import 'sync_steps_android.dart';

class ConflictsScreenAndroid extends StatelessWidget {
  const ConflictsScreenAndroid({super.key, required this.viewModel});

  final ConflictsViewModel viewModel;

  @override
  Widget build(BuildContext context) => ConflictsView(
    viewModel: viewModel,
    onMessage: showMessageAndroid,
    builder: (context, view) {
      final l10n = context.l10n;
      final isDone = viewModel.conflicts?.isEmpty ?? false;
      return Scaffold(
        appBar: AppBar(title: Text(l10n.conflictsTitle)),
        body: switch ((viewModel.conflicts, viewModel.problem)) {
          ([], _) => _Done(viewModel.outcomes),
          (final conflicts?, _) => _Conflicts(view, conflicts),
          (null, final problem?) => RetryView(
            error: problem,
            onRetry: view.retry,
          ),
          (null, null) => const Center(child: CircularProgressIndicator()),
        },
        bottomNavigationBar: isDone
            ? BottomButtonAndroid(
                label: l10n.doneAction,
                onPressed: () => Navigator.of(context).pop(),
              )
            : null,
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
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        SyncLeadAndroid(l10n.conflictsLead),
        TitledListAndroid(
          title: l10n.conflictsCount(conflicts.length),
          children: [
            for (final conflict in conflicts)
              ListTile(
                key: ValueKey(conflict.copy.id),
                leading: GroupedListIcon(
                  conflict.item.icon.android,
                  letters: itemLetters(conflict.item.name),
                ),
                title: Text(conflict.item.title(l10n)),
                subtitle: Text(conflict.details(context)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  view.open(conflict)();
                },
              ),
          ],
        ),
      ],
    );
  }
}

class _Done extends StatelessWidget {
  const _Done(this.outcomes);

  final List<ConflictOutcome> outcomes;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
          child: Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              l10n.conflictsDone,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
        ),
        SyncLeadAndroid(
          outcomes.isEmpty ? l10n.conflictsNone : l10n.conflictsDoneText,
        ),
        const SizedBox(height: 16),
        GroupedList(
          children: [
            for (final outcome in outcomes)
              ListTile(
                minTileHeight: 56,
                leading: Icon(
                  Icons.check_circle_outline,
                  color: context.vossken.success,
                ),
                title: Text(outcome.text(l10n)),
              ),
          ],
        ),
      ],
    );
  }
}
