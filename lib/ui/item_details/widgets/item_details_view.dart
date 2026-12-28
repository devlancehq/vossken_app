import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../domain/models/item/duplicate_result.dart';
import '../../../domain/models/item/field_kind.dart';
import '../../../domain/models/item/item_field.dart';
import '../../../domain/models/item/vault_item.dart';
import '../../../l10n/l10n.dart';
import '../../../utils/command.dart';
import '../../core/ui/app_link.dart';
import '../../core/ui/command_listener.dart';
import '../view_models/item_details_viewmodel.dart';

/// What the buttons of a field do.
enum FieldAction { show, hide, open, saveFile, copy }

/// What the details have in common on every platform: the actions, asking
/// before a delete, and closing when the item is gone. [builder] draws the
/// platform's look.
class ItemDetailsView extends StatefulWidget {
  const ItemDetailsView({
    super.key,
    required this.viewModel,
    required this.confirmDelete,
    required this.openPasskey,
    required this.openAppLink,
    required this.onError,
    required this.showMessage,
    required this.onOpenItem,
    required this.onClose,
    this.onCopied,
    required this.builder,
  });

  final ItemDetailsViewModel viewModel;

  /// True if the item can be deleted.
  final Future<bool?> Function(BuildContext context, VaultItem item)
  confirmDelete;

  /// Shows a passkey. True if it can be deleted.
  final Future<bool> Function(
    BuildContext context,
    ItemField field, {
    DateTime? lastUsed,
  })
  openPasskey;

  /// Shows a linked app. Returns what the user wants to do with it.
  final Future<AppLinkAction?> Function(BuildContext context, ItemField field)
  openAppLink;
  final void Function(BuildContext context, Exception error) onError;

  /// Ends when the user can go on.
  final Future<void> Function(
    BuildContext context, {
    required String title,
    required String message,
  })
  showMessage;

  /// Shows another item in place of this one.
  final void Function(String id) onOpenItem;
  final VoidCallback onClose;

  /// For more feedback than the button of the field gives.
  final void Function(BuildContext context, ItemField field)? onCopied;
  final Widget Function(BuildContext context, ItemDetailsViewState view)
  builder;

  @override
  State<ItemDetailsView> createState() => ItemDetailsViewState();
}

class ItemDetailsViewState extends State<ItemDetailsView> {
  bool _asking = false;
  bool _closed = false;
  ItemField? _copying;

  ItemDetailsViewModel get _viewModel => widget.viewModel;

  /// An item from a newer version can only be deleted.
  bool get canChange => !(_viewModel.item?.unsupported ?? true);

  @override
  void initState() {
    super.initState();
    _viewModel.addListener(_onChange);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    if (!_viewModel.isGone || _closed) return;
    _closed = true;
    if (_asking) Navigator.of(context, rootNavigator: true).pop();
    widget.onClose();
  }

  List<FieldAction> actionsOf(ItemField field) => [
    if (_viewModel.canReveal(field))
      _viewModel.isRevealed(field) ? FieldAction.hide : FieldAction.show,
    if (_viewModel.linkOf(field) != null) FieldAction.open,
    if (_viewModel.canSaveFile(field)) FieldAction.saveFile,
    if (_viewModel.canCopy(field)) FieldAction.copy,
  ];

  void run(FieldAction action, ItemField field) {
    switch (action) {
      case FieldAction.show || FieldAction.hide:
        unawaited(_viewModel.toggle.execute(field));
      case FieldAction.open:
        unawaited(_viewModel.openLink.execute(field));
      case FieldAction.saveFile:
        unawaited(_viewModel.saveFile.execute(field));
      case FieldAction.copy:
        if (_viewModel.copy.running) return;
        _copying = field;
        unawaited(_viewModel.copy.execute(field));
    }
  }

  void duplicate() {
    final item = _viewModel.item;
    if (item == null || !canChange || _asking) return;
    unawaited(
      _viewModel.duplicate.execute(context.l10n.itemCopyName(item.name)),
    );
  }

  Future<void> delete() async {
    final item = _viewModel.item;
    if (item == null || _asking || _viewModel.delete.running) return;
    _asking = true;
    final confirmed = await widget.confirmDelete(context, item);
    _asking = false;
    if (confirmed == true && mounted && !_closed) {
      unawaited(_viewModel.delete.execute());
    }
  }

  /// Shows a passkey or linked app.
  Future<void> openReadOnly(ItemField field) async {
    final isApp = field.kind == FieldKind.androidApp;
    final lastUsed = isApp ? null : await _viewModel.passkeyLastUsed(field);
    if (!mounted || _closed || _asking || _viewModel.removeReadOnly.running) {
      return;
    }
    _asking = true;
    final bool removes;
    if (isApp) {
      final action = await widget.openAppLink(context, field);
      removes = action == AppLinkAction.remove;
      if (action == AppLinkAction.copy && mounted && !_closed) {
        run(FieldAction.copy, field);
      }
    } else {
      removes = await widget.openPasskey(context, field, lastUsed: lastUsed);
    }
    _asking = false;
    if (removes && mounted && !_closed) {
      unawaited(_viewModel.removeReadOnly.execute(field));
    }
  }

  Future<void> _onDuplicated(
    BuildContext context,
    DuplicateResult result,
  ) async {
    if (!result.isComplete) {
      final l10n = context.l10n;
      await widget.showMessage(
        context,
        title: l10n.itemDuplicated,
        message: [
          if (result.skippedPasskeys > 0) l10n.itemDuplicateNoPasskeys,
          if (result.skippedUnknown > 0) l10n.itemDuplicateNoUnknown,
        ].join(' '),
      );
    }
    if (mounted && !_closed) widget.onOpenItem(result.id);
  }

  void _onCopied(BuildContext context) {
    if (_copying case final field?) widget.onCopied?.call(context, field);
  }

  Widget _listen<T>(
    Command<T> command,
    Widget child, [
    void Function(BuildContext context, T value)? onOk,
  ]) => CommandListener(
    command: command,
    onOk: onOk,
    onError: widget.onError,
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    Widget child = ListenableBuilder(
      listenable: Listenable.merge([_viewModel, _viewModel.load]),
      builder: (context, _) => widget.builder(context, this),
    );
    child = _listen(_viewModel.toggle, child);
    child = _listen(_viewModel.openLink, child);
    child = _listen(_viewModel.saveFile, child);
    child = _listen(_viewModel.delete, child);
    child = _listen(_viewModel.removeReadOnly, child);
    child = _listen(
      _viewModel.copy,
      child,
      (context, _) => _onCopied(context),
    );
    return _listen(
      _viewModel.duplicate,
      child,
      (context, result) => unawaited(_onDuplicated(context, result)),
    );
  }
}

/// Whether the field's text can be long, so that it gets room for more lines.
bool isLongText(ItemField field) => field.kind == FieldKind.note;
