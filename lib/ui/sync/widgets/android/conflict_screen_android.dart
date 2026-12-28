import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/conflict/conflict_choice.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/item_icons.dart';
import '../../../core/ui/android/bottom_button_android.dart';
import '../../../core/ui/android/error_snack_bar_android.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../../core/ui/android/page_note_android.dart';
import '../../../core/ui/android/titled_list_android.dart';
import '../../../core/ui/android/visibility_button_android.dart';
import '../../../core/ui/retry_view.dart';
import '../../view_models/conflict_viewmodel.dart';
import '../conflict_view.dart';
import '../conflicts_text.dart';
import 'sync_steps_android.dart';

class ConflictScreenAndroid extends StatelessWidget {
  const ConflictScreenAndroid({super.key, required this.viewModel});

  final ConflictViewModel viewModel;

  @override
  Widget build(BuildContext context) => ConflictView(
    viewModel: viewModel,
    onDone: (context, choice) => Navigator.of(context).pop(choice),
    onError: showErrorAndroid,
    builder: (context, view) {
      final l10n = context.l10n;
      return Scaffold(
        appBar: AppBar(title: Text(viewModel.itemName(l10n))),
        body: switch ((viewModel.comparison, viewModel.problem)) {
          (_?, _) => _Choice(view),
          (null, final problem?) => RetryView(
            error: problem,
            onRetry: view.retry,
          ),
          (null, null) => const Center(child: CircularProgressIndicator()),
        },
        bottomNavigationBar: viewModel.comparison == null
            ? null
            : BottomButtonAndroid(
                label: l10n.conflictKeepAction,
                isBusy: view.isBusy,
                onPressed: view.keep,
              ),
      );
    },
  );
}

class _Choice extends StatelessWidget {
  const _Choice(this.view);

  final ConflictViewState view;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = view.viewModel;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: Semantics(
              header: true,
              child: Text(
                l10n.conflictTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
          ),
          SyncLeadAndroid(viewModel.lead(l10n)),
          TitledListAndroid(
            title: l10n.conflictCompare,
            children: [
              for (final row in viewModel.rows(l10n))
                ListTile(
                  leading: GroupedListIcon(
                    row.icon?.android ?? Icons.folder_outlined,
                  ),
                  title: Text(row.title),
                  subtitle: Text(row.text),
                  trailing: switch (view.toggle(row.field)) {
                    final toggle? => VisibilityButtonAndroid(
                      obscured: !view.isRevealed(row.field),
                      label: row.label,
                      onPressed: toggle,
                    ),
                    null => null,
                  },
                  contentPadding: const EdgeInsetsDirectional.only(
                    start: 16,
                    end: 8,
                  ),
                ),
            ],
          ),
          RadioGroup<ConflictChoice>(
            groupValue: viewModel.choice,
            onChanged: (value) => viewModel.setChoice(value!),
            child: TitledListAndroid(
              title: l10n.conflictKeep,
              children: [
                for (final choice in ConflictChoice.values)
                  RadioListTile(
                    value: choice,
                    title: Text(viewModel.choiceTitle(context, choice)),
                    subtitle: Text(viewModel.choiceText(l10n, choice)),
                    contentPadding: const EdgeInsetsDirectional.only(
                      start: 8,
                      end: 16,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PageNoteAndroid(l10n.conflictNote, icon: Icons.sync),
        ],
      ),
    );
  }
}
