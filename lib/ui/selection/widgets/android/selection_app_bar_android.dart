import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/themes/android_theme.dart';
import '../../view_models/selection.dart';
import '../selection_actions.dart';

/// Takes the place of a page's app bar while entries are selected.
class SelectionAppBarAndroid extends StatelessWidget
    implements PreferredSizeWidget {
  const SelectionAppBarAndroid({
    super.key,
    required this.selection,
    required this.actions,
  });

  final Selection selection;
  final SelectionActionsState actions;

  @override
  Size get preferredSize => const Size.fromHeight(AndroidTheme.toolbarHeight);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = Theme.of(context).colorScheme.error;
    return AppBar(
      leading: IconButton(
        onPressed: selection.stop,
        tooltip: l10n.cancelAction,
        icon: const Icon(Icons.close),
      ),
      title: Semantics(
        liveRegion: true,
        child: Text(l10n.selectionCount(selection.count)),
      ),
      actionsPadding: const EdgeInsetsDirectional.only(end: 4),
      actions: [
        IconButton(
          onPressed: selection.toggleAll,
          tooltip: selection.hasAll ? l10n.selectionNone : l10n.selectionAll,
          icon: Icon(selection.hasAll ? Icons.deselect : Icons.select_all),
        ),
        IconButton(
          onPressed: selection.canMove
              ? () => unawaited(actions.moveSelected(selection))
              : null,
          tooltip: l10n.itemMoveAction,
          icon: const Icon(Icons.drive_file_move_outlined),
        ),
        IconButton(
          color: error,
          onPressed: selection.count == 0
              ? null
              : () => unawaited(actions.deleteSelected(selection)),
          tooltip: l10n.deleteAction,
          icon: const Icon(Icons.delete_outlined),
        ),
      ],
    );
  }
}
