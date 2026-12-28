import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../domain/models/folder/selection_counts.dart';
import '../../../l10n/l10n.dart';
import '../../../routing/routes.dart';
import '../../../utils/result.dart';
import '../../core/ui/android/error_snack_bar_android.dart';
import '../../core/ui/desktop/error_toast_desktop.dart';
import '../../core/ui/ios/error_dialog_ios.dart';
import '../../core/ui/ios/message_ios.dart';
import '../view_models/move_viewmodel.dart';
import '../view_models/selection.dart';
import '../view_models/selection_delete_viewmodel.dart';
import 'android/selection_delete_dialog_android.dart';
import 'desktop/move_dialog_desktop.dart';
import 'desktop/selection_delete_dialog_desktop.dart';
import 'ios/selection_delete_dialog_ios.dart';
import 'selection_text.dart';

/// Moves and deletes folders and items. [builder] gets the actions.
///
/// Has to stay in place while an action runs. The message about a move goes
/// away together with this widget.
class SelectionActions extends StatefulWidget {
  const SelectionActions({
    super.key,
    this.onMoved,
    this.onDeleted,
    this.onOpen,
    required this.builder,
  });

  final void Function(List<String> ids)? onMoved;
  final void Function(List<String> ids)? onDeleted;

  /// Opens the folder that [ids] were moved to, or the top level. Defaults to
  /// the folder's own page.
  final void Function(String? folderId, List<String> ids)? onOpen;
  final Widget Function(BuildContext context, SelectionActionsState actions)
  builder;

  @override
  State<SelectionActions> createState() => SelectionActionsState();
}

class SelectionActionsState extends State<SelectionActions> {
  late final SelectionDeleteViewModel _viewModel;
  bool _busy = false;
  VoidCallback? _hideMessage;

  @override
  void initState() {
    super.initState();
    _viewModel = SelectionDeleteViewModel(itemRepository: context.read());
  }

  @override
  void dispose() {
    _hideMessage?.call();
    _viewModel.dispose();
    super.dispose();
  }

  /// Lets the user pick a folder and moves everything there. The selection
  /// ends when that is done.
  Future<void> moveSelected(Selection selection) =>
      _run(() => _move(_idsOf(selection), selection));

  Future<void> move(String id) => _run(() => _move([id]));

  /// Asks before it deletes. The selection ends when that is done.
  Future<void> deleteSelected(Selection selection) =>
      _run(() => _delete(_idsOf(selection), selection));

  static List<String> _idsOf(Selection selection) => selection.ids.toList();

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    _busy = true;
    try {
      await action();
    } finally {
      _busy = false;
    }
  }

  Future<void> _move(List<String> ids, [Selection? selection]) async {
    if (ids.isEmpty) return;
    final outcome = await switch (defaultTargetPlatform) {
      TargetPlatform.android ||
      TargetPlatform.iOS => context.push<MoveOutcome>(Routes.move, extra: ids),
      _ => showMoveDialogDesktop(context, ids),
    };
    if (outcome == null || !mounted) return;
    selection?.stop();
    widget.onMoved?.call(ids);
    _hideMessage?.call();
    final l10n = context.l10n;
    final showMessage = switch (defaultTargetPlatform) {
      TargetPlatform.android => showActionMessageAndroid,
      TargetPlatform.iOS => showActionMessageIos,
      _ => showActionMessageDesktop,
    };
    _hideMessage = showMessage(
      context,
      message: outcome.text(l10n),
      action: l10n.movedOpenAction,
      onAction: () => _open(outcome.folder?.id, ids),
    );
  }

  void _open(String? folderId, List<String> ids) {
    if (!mounted) return;
    if (widget.onOpen case final onOpen?) return onOpen(folderId, ids);
    if (folderId == null) return context.go(Routes.vault);
    context.go(Routes.folder(folderId), extra: context.l10n.vaultTitle);
  }

  Future<void> _delete(List<String> ids, Selection selection) async {
    if (ids.isEmpty) return;
    await _viewModel.check.execute(ids);
    if (!mounted) return;
    switch (_viewModel.check.result) {
      case Ok(value: final counts):
        if (await _confirm(counts, ids.length) != true) return;
      case Error(:final error):
        return _showError(error);
      case null:
        return;
    }
    if (!mounted) return;
    await _viewModel.delete.execute(ids);
    if (!mounted) return;
    switch (_viewModel.delete.result) {
      case Ok():
        selection.stop();
        widget.onDeleted?.call(ids);
      case Error(:final error):
        _showError(error);
      case null:
        return;
    }
  }

  Future<bool?> _confirm(SelectionCounts counts, int selected) =>
      switch (defaultTargetPlatform) {
        TargetPlatform.android => showSelectionDeleteDialogAndroid,
        TargetPlatform.iOS => showSelectionDeleteDialogIos,
        _ => showSelectionDeleteDialogDesktop,
      }(context, counts, selected);

  void _showError(Exception error) {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        showErrorAndroid(context, error);
      case TargetPlatform.iOS:
        unawaited(showErrorIos(context, error));
      case _:
        showErrorDesktop(context, error);
    }
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, this);
}
