import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/models/conflict/conflict_choice.dart';
import '../../../domain/models/conflict/item_conflict.dart';
import '../../../l10n/l10n.dart';
import '../../../routing/routes.dart';
import '../view_models/conflicts_viewmodel.dart';
import 'conflicts_text.dart';

/// What the phones have in common on the page with the conflict copies.
/// [builder] draws the platform's look.
class ConflictsView extends StatefulWidget {
  const ConflictsView({
    super.key,
    required this.viewModel,
    required this.onMessage,
    required this.builder,
  });

  final ConflictsViewModel viewModel;
  final void Function(BuildContext context, String message) onMessage;
  final Widget Function(BuildContext context, ConflictsViewState view) builder;

  @override
  State<ConflictsView> createState() => ConflictsViewState();
}

class ConflictsViewState extends State<ConflictsView> {
  ConflictsViewModel get viewModel => widget.viewModel;

  void retry() => unawaited(viewModel.load.execute());

  VoidCallback open(ItemConflict conflict) =>
      () => unawaited(_open(conflict));

  Future<void> _open(ItemConflict conflict) async {
    final copyId = conflict.copy.id;
    final name = conflict.item.title(context.l10n);
    final choice = await context.push<ConflictChoice>(
      Routes.conflict(copyId),
    );
    if (choice == null || !mounted) return;
    final outcome = (name: name, choice: choice);
    viewModel.addOutcome(outcome);
    // The last one is followed by a list of all outcomes.
    final isLast =
        viewModel.conflicts?.every((left) => left.copy.id == copyId) ?? false;
    if (!isLast) widget.onMessage(context, outcome.text(context.l10n));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel,
    builder: (context, _) => widget.builder(context, this),
  );
}
