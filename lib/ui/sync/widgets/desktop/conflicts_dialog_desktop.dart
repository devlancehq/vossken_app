import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show CircularProgressIndicator;
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/conflict/conflict_choice.dart';
import '../../../../domain/models/conflict/item_conflict.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/error_text.dart';
import '../../../core/item_icons.dart';
import '../../../core/item_letters.dart';
import '../../../core/themes/desktop_theme.dart';
import '../../../core/ui/desktop/action_button_desktop.dart';
import '../../../core/ui/desktop/dialog_desktop.dart';
import '../../../core/ui/desktop/error_toast_desktop.dart';
import '../../../core/ui/desktop/grouped_list_desktop.dart';
import '../../view_models/conflict_viewmodel.dart';
import '../../view_models/conflicts_viewmodel.dart';
import '../conflict_view.dart';
import '../conflicts_text.dart';
import 'sync_steps_desktop.dart';

/// Lists the conflict copies and asks which versions to keep.
Future<void> showConflictsDialogDesktop(BuildContext context) =>
    showDialogDesktop<void>(
      context: context,
      barrierLabel: context.l10n.closeAction,
      builder: (context) => const _Conflicts(),
    );

const _constraints = BoxConstraints(maxWidth: 560);

class _Conflicts extends StatefulWidget {
  const _Conflicts();

  @override
  State<_Conflicts> createState() => _ConflictsState();
}

class _ConflictsState extends State<_Conflicts> {
  late final ConflictsViewModel _viewModel;

  /// The one that is being decided, in place of the list.
  ItemConflict? _open;

  @override
  void initState() {
    super.initState();
    _viewModel = ConflictsViewModel(conflictRepository: context.read());
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _close(ItemConflict conflict, ConflictChoice? choice) {
    if (choice != null) {
      _viewModel.addOutcome((
        name: conflict.item.title(context.l10n),
        choice: choice,
      ));
    }
    setState(() => _open = null);
  }

  @override
  Widget build(BuildContext context) => switch (_open) {
    final conflict? => _Conflict(
      key: ValueKey(conflict.copy.id),
      copyId: conflict.copy.id,
      onDone: (choice) => _close(conflict, choice),
    ),
    null => ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) => _list(context),
    ),
  };

  Widget _list(BuildContext context) {
    final l10n = context.l10n;
    final conflicts = _viewModel.conflicts;
    final problem = _viewModel.problem;
    final outcomes = _viewModel.outcomes;
    final (title, text) = switch (conflicts) {
      null when problem != null => (l10n.errorTitle, errorText(l10n, problem)),
      null => (l10n.conflictsTitle, null),
      [] => (
        l10n.conflictsDone,
        outcomes.isEmpty ? l10n.conflictsNone : l10n.conflictsDoneText,
      ),
      _ => (l10n.conflictsCount(conflicts.length), l10n.conflictsLead),
    };
    return ShadDialog(
      constraints: _constraints,
      title: Semantics(liveRegion: true, child: Text(title)),
      description: text == null ? null : Text(text),
      closeIcon: const SizedBox.shrink(),
      actionsPinned: true,
      actions: [
        if (conflicts == null && problem != null)
          ShadButton(
            onPressed: () => unawaited(_viewModel.load.execute()),
            child: Text(l10n.retryAction),
          ),
        ShadButton.outline(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            conflicts?.isEmpty ?? false ? l10n.doneAction : l10n.closeAction,
          ),
        ),
      ],
      child: switch (conflicts) {
        null when problem != null => null,
        null => const _Loading(),
        [] when outcomes.isEmpty => null,
        [] => GroupedListDesktop(
          children: [
            for (final outcome in outcomes)
              GroupedRowDesktop(
                icon: LucideIcons.check,
                title: outcome.text(l10n),
              ),
          ],
        ),
        _ => GroupedListDesktop(
          children: [
            for (final conflict in conflicts)
              GroupedRowDesktop(
                key: ValueKey(conflict.copy.id),
                icon: conflict.item.icon.desktop,
                letters: itemLetters(conflict.item.name),
                title: conflict.item.title(l10n),
                details: conflict.details(context),
                trailing: const Icon(LucideIcons.chevronRight, size: 16),
                onPressed: () => setState(() => _open = conflict),
              ),
          ],
        ),
      },
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const Center(
    heightFactor: 1,
    child: SizedBox.square(
      dimension: 24,
      child: CircularProgressIndicator(strokeWidth: 2),
    ),
  );
}

class _Conflict extends StatefulWidget {
  const _Conflict({super.key, required this.copyId, required this.onDone});

  final String copyId;

  /// Goes back to the list, with null if nothing was decided.
  final ValueChanged<ConflictChoice?> onDone;

  @override
  State<_Conflict> createState() => _ConflictState();
}

class _ConflictState extends State<_Conflict> {
  late final ConflictViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ConflictViewModel(
      copyId: widget.copyId,
      conflictRepository: context.read(),
      itemRepository: context.read(),
      folderRepository: context.read(),
      screenProtectionRepository: context.read(),
      sessionRepository: context.read(),
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConflictView(
    viewModel: _viewModel,
    onDone: (_, choice) => widget.onDone(choice),
    onError: showErrorDesktop,
    builder: (context, view) {
      final l10n = context.l10n;
      final problem = _viewModel.problem;
      final isLoaded = _viewModel.comparison != null;
      return ShadDialog(
        constraints: _constraints,
        title: Text(l10n.conflictTitle),
        description: isLoaded
            ? Text(_viewModel.lead(l10n))
            : problem == null
            ? null
            : Text(errorText(l10n, problem)),
        closeIcon: const SizedBox.shrink(),
        actionsPinned: true,
        actionsAxis: Axis.horizontal,
        actions: [
          Flexible(
            child: OverflowBar(
              alignment: MainAxisAlignment.end,
              overflowAlignment: OverflowBarAlignment.end,
              spacing: 8,
              overflowSpacing: 8,
              children: [
                ShadButton.outline(
                  enabled: !view.isBusy,
                  onPressed: () => widget.onDone(null),
                  child: Text(l10n.cancelAction),
                ),
                if (isLoaded)
                  SyncActionDesktop(
                    label: l10n.conflictKeepAction,
                    isBusy: view.isBusy,
                    onPressed: view.keep,
                  )
                else if (problem != null)
                  ShadButton(
                    onPressed: view.retry,
                    child: Text(l10n.retryAction),
                  ),
              ],
            ),
          ),
        ],
        child: isLoaded
            ? _Choice(view)
            : problem == null
            ? const _Loading()
            : null,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        GroupedListDesktop(
          title: l10n.conflictCompare,
          children: [
            for (final row in viewModel.rows(l10n))
              GroupedRowDesktop(
                icon: row.icon?.desktop ?? LucideIcons.folder,
                title: row.title,
                details: row.text,
                trailing: switch (view.toggle(row.field)) {
                  final toggle? => ActionButtonDesktop(
                    label: view.isRevealed(row.field)
                        ? l10n.hideSecret(row.label)
                        : l10n.showSecret(row.label),
                    icon: view.isRevealed(row.field)
                        ? LucideIcons.eyeOff
                        : LucideIcons.eye,
                    onPressed: toggle,
                  ),
                  null => null,
                },
              ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.conflictKeep,
                style: DesktopTheme.captionStyle(
                  context,
                ).copyWith(fontWeight: FontWeight.w500),
              ),
            ),
            ShadRadioGroup<ConflictChoice>(
              initialValue: viewModel.choice,
              spacing: 14,
              onChanged: (value) => viewModel.setChoice(value!),
              items: [
                for (final choice in ConflictChoice.values)
                  ShadRadio(
                    value: choice,
                    label: Text(viewModel.choiceTitle(context, choice)),
                    sublabel: Text(viewModel.choiceText(l10n, choice)),
                  ),
              ],
            ),
          ],
        ),
        Text(l10n.conflictNote, style: ShadTheme.of(context).textTheme.muted),
      ],
    );
  }
}
