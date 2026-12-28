import 'package:flutter/widgets.dart';

import '../view_models/selection.dart';
import 'selection_actions.dart';

/// A page with a list whose entries can be selected. Going back ends the
/// selection first.
class SelectionPage extends StatelessWidget {
  const SelectionPage({
    super.key,
    required this.selection,
    required this.listenable,
    required this.builder,
  });

  final Selection selection;

  /// What the page shows besides the selection.
  final Listenable listenable;
  final Widget Function(BuildContext context, SelectionActionsState actions)
  builder;

  @override
  Widget build(BuildContext context) => SelectionActions(
    builder: (context, actions) => ListenableBuilder(
      listenable: Listenable.merge([listenable, selection]),
      builder: (context, _) => PopScope(
        canPop: !selection.isActive,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) selection.stop();
        },
        child: builder(context, actions),
      ),
    ),
  );
}
