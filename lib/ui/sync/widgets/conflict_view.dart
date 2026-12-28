import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../domain/models/conflict/conflict_choice.dart';
import '../../../domain/models/conflict/conflict_comparison.dart';
import '../../core/ui/command_listener.dart';
import '../view_models/conflict_viewmodel.dart';

/// What the platforms have in common where the user chooses a version.
/// [builder] draws the platform's look.
class ConflictView extends StatefulWidget {
  const ConflictView({
    super.key,
    required this.viewModel,
    required this.onDone,
    required this.onError,
    required this.builder,
  });

  final ConflictViewModel viewModel;

  /// Called once with what was kept, or with null if the conflict was settled
  /// elsewhere.
  final void Function(BuildContext context, ConflictChoice? choice) onDone;
  final void Function(BuildContext context, Exception error) onError;
  final Widget Function(BuildContext context, ConflictViewState view) builder;

  @override
  State<ConflictView> createState() => ConflictViewState();
}

class ConflictViewState extends State<ConflictView> {
  bool _isDone = false;

  ConflictViewModel get viewModel => widget.viewModel;

  bool get isBusy => viewModel.keep.running;

  void retry() => unawaited(viewModel.load.execute());

  /// Null while a choice is carried out.
  VoidCallback? get keep => isBusy || viewModel.comparison == null
      ? null
      : () => unawaited(viewModel.keep.execute());

  /// Null if there is nothing hidden to compare.
  VoidCallback? toggle(FieldComparison? field) =>
      field == null || !viewModel.canReveal(field)
      ? null
      : () => unawaited(viewModel.toggle.execute(field));

  bool isRevealed(FieldComparison? field) =>
      field != null && viewModel.revealed(field) != null;

  @override
  void initState() {
    super.initState();
    viewModel.addListener(_onChange);
  }

  @override
  void dispose() {
    viewModel.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    if (viewModel.isGone) _finish(null);
  }

  void _finish(ConflictChoice? choice) {
    if (_isDone) return;
    _isDone = true;
    widget.onDone(context, choice);
  }

  @override
  Widget build(BuildContext context) => CommandListener(
    command: viewModel.keep,
    onOk: (_, choice) => _finish(choice),
    onError: widget.onError,
    child: CommandListener(
      command: viewModel.toggle,
      onError: widget.onError,
      child: ListenableBuilder(
        listenable: Listenable.merge([viewModel, viewModel.keep]),
        builder: (context, _) => PopScope(
          canPop: !isBusy,
          child: widget.builder(context, this),
        ),
      ),
    ),
  );
}
