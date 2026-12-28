import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../domain/models/conflict/conflict_choice.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/item_icons.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/ios/action_button_ios.dart';
import '../../../core/ui/ios/error_dialog_ios.dart';
import '../../../core/ui/ios/icon_list_tile_ios.dart';
import '../../../core/ui/ios/option_tile_ios.dart';
import '../../../core/ui/ios/page_note_ios.dart';
import '../../../core/ui/ios/step_page_ios.dart';
import '../../../core/ui/ios/titled_list_ios.dart';
import '../../../core/ui/ios/visibility_button_ios.dart';
import '../../../core/ui/retry_view.dart';
import '../../view_models/conflict_viewmodel.dart';
import '../conflict_view.dart';
import '../conflicts_text.dart';
import 'sync_steps_ios.dart';

class ConflictScreenIos extends StatelessWidget {
  const ConflictScreenIos({super.key, required this.viewModel});

  final ConflictViewModel viewModel;

  @override
  Widget build(BuildContext context) => ConflictView(
    viewModel: viewModel,
    onDone: (context, choice) => Navigator.of(context).pop(choice),
    onError: showErrorIos,
    builder: (context, view) {
      final l10n = context.l10n;
      return StepPageIos(
        title: viewModel.itemName(l10n),
        isStart: true,
        bottom: viewModel.comparison == null
            ? null
            : ActionButtonIos(
                label: l10n.conflictKeepAction,
                busy: view.isBusy,
                onPressed: view.keep,
              ),
        children: switch ((viewModel.comparison, viewModel.problem)) {
          (_?, _) => _choice(context, view),
          (null, final problem?) => [
            RetryView(error: problem, onRetry: view.retry),
          ],
          (null, null) => const [CupertinoActivityIndicator()],
        },
      );
    },
  );

  List<Widget> _choice(BuildContext context, ConflictViewState view) {
    final l10n = context.l10n;
    return [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.conflictTitle,
              style: CupertinoTheme.of(context).textTheme.title2.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SyncLeadIos(viewModel.lead(l10n)),
        ],
      ),
      TitledListIos(
        title: l10n.conflictCompare,
        children: [
          for (final row in viewModel.rows(l10n))
            IconListTileIos(
              icon: row.icon?.ios ?? CupertinoIcons.folder,
              title: row.title,
              titleLines: 2,
              subtitle: row.text,
              subtitleLines: 100,
              trailing: switch (view.toggle(row.field)) {
                final toggle? => VisibilityButtonIos(
                  obscured: !view.isRevealed(row.field),
                  label: row.label,
                  onPressed: toggle,
                ),
                null => null,
              },
            ),
        ],
      ),
      TitledListIos(
        title: l10n.conflictKeep,
        dividerInset: 0,
        children: [
          for (final choice in ConflictChoice.values)
            OptionTileIos(
              label: viewModel.choiceTitle(context, choice),
              details: viewModel.choiceText(l10n, choice),
              selected: viewModel.choice == choice,
              onTap: () => viewModel.setChoice(choice),
            ),
        ],
      ),
      PageNoteIos(
        l10n.conflictNote,
        icon: CupertinoIcons.arrow_2_circlepath,
      ),
    ];
  }
}
