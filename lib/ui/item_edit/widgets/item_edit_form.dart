import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../domain/errors.dart';
import '../../../domain/models/item/field_draft.dart';
import '../../../domain/models/item/field_kind.dart';
import '../../../domain/models/item/item_field.dart';
import '../../../utils/result.dart';
import '../../core/ui/app_link.dart';
import '../../core/ui/command_listener.dart';
import '../view_models/item_edit_viewmodel.dart';
import 'field_form.dart';

/// What the item forms have in common: which sheet follows which, asking
/// before changes are lost, and closing after saving. [builder] draws the
/// platform's look.
class ItemEditForm extends StatefulWidget {
  const ItemEditForm({
    super.key,
    required this.viewModel,
    required this.pickKind,
    required this.showField,
    required this.openPasskey,
    required this.openAppLink,
    required this.confirmDiscard,
    required this.onError,
    required this.onClose,
    required this.onSaved,
    required this.builder,
  });

  final ItemEditViewModel viewModel;

  /// Lets the user choose what a new field holds.
  final Future<FieldKind?> Function(BuildContext context) pickKind;

  /// Shows a [FieldForm]. The draft is null for a new field.
  final Future<FieldFormResult?> Function(
    BuildContext context,
    FieldKind kind,
    FieldDraft? draft,
  )
  showField;

  /// Shows a passkey. True if it can be removed.
  final Future<bool> Function(BuildContext context, ItemField field)
  openPasskey;

  /// Shows a linked app. Returns what the user wants to do with it.
  final Future<AppLinkAction?> Function(
    BuildContext context,
    ItemField field, {
    bool canCopy,
  })
  openAppLink;

  /// True if the changes can be lost.
  final Future<bool?> Function(BuildContext context) confirmDiscard;
  final void Function(BuildContext context, Exception error) onError;

  /// Called when the form is left without saving.
  final VoidCallback onClose;
  final void Function(String id) onSaved;
  final Widget Function(BuildContext context, ItemEditFormState form) builder;

  @override
  State<ItemEditForm> createState() => ItemEditFormState();
}

class ItemEditFormState extends State<ItemEditForm> {
  bool _asking = false;

  /// A saved field is read or shown.
  bool _editing = false;
  bool _fieldShown = false;

  /// First used once the item is loaded.
  late final name = TextEditingController(text: _viewModel.name);

  ItemEditViewModel get _viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel.addListener(_onChange);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onChange);
    name.dispose();
    super.dispose();
  }

  void _onChange() {
    if (!_fieldShown || !_viewModel.mustCloseField) return;
    _fieldShown = false;
    // Another sheet can be open on top of the field.
    Navigator.of(
      context,
      rootNavigator: true,
    ).popUntil((route) => route is! PopupRoute);
    widget.onError(context, const AppException(AppError.screenCaptured));
  }

  /// Does nothing while the item can't be saved.
  void save() {
    if (!_viewModel.canSave) return;
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(_viewModel.save.execute());
  }

  /// Closes the form, after asking if there are changes.
  Future<void> cancel() async {
    if (_asking || _viewModel.save.running) return;
    if (_viewModel.hasChanges) {
      _asking = true;
      final discard = await widget.confirmDiscard(context);
      _asking = false;
      if (discard != true || !mounted) return;
    }
    widget.onClose();
  }

  Future<void> addField() async {
    FocusManager.instance.primaryFocus?.unfocus();
    while (true) {
      if (!mounted) return;
      final kind = await widget.pickKind(context);
      if (kind == null || !mounted) return;
      switch (await widget.showField(context, kind, null)) {
        case FieldFormBack():
          continue;
        case FieldFormSaved(:final draft):
          if (mounted) _viewModel.addField(draft);
        case FieldFormRemoved() || null:
      }
      return;
    }
  }

  Future<void> editField(EditedField field) async {
    if (_editing) return;
    _editing = true;
    FocusManager.instance.primaryFocus?.unfocus();
    final opened = await _viewModel.openField(field);
    if (!mounted) return;
    switch (opened) {
      case Error(:final error):
        widget.onError(context, error);
      case Ok(:final value):
        _fieldShown = true;
        final result = await widget.showField(context, value.kind, value);
        if (!mounted) return;
        _fieldShown = false;
        switch (result) {
          case FieldFormSaved(:final draft):
            _viewModel.updateField(field.key, draft);
          case FieldFormRemoved():
            _viewModel.removeField(field.key);
          case FieldFormBack() || null:
        }
        _viewModel.closeField();
    }
    _editing = false;
  }

  /// Shows a passkey or linked app.
  Future<void> openReadOnly(ItemField field) async {
    if (_editing) return;
    _editing = true;
    FocusManager.instance.primaryFocus?.unfocus();
    final removes = field.kind == FieldKind.androidApp
        ? await widget.openAppLink(context, field, canCopy: false) ==
              AppLinkAction.remove
        : await widget.openPasskey(context, field);
    _editing = false;
    if (removes && mounted) _viewModel.removeReadOnly(field.id);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        _viewModel,
        _viewModel.load,
        _viewModel.save,
      ]),
      builder: (context, _) => CommandListener(
        command: _viewModel.save,
        onOk: (_, id) => widget.onSaved(id),
        onError: widget.onError,
        child: PopScope(
          canPop: !_viewModel.hasChanges && !_viewModel.save.running,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) unawaited(cancel());
          },
          child: AbsorbPointer(
            absorbing: _viewModel.save.running,
            child: Builder(
              builder: (context) => widget.builder(context, this),
            ),
          ),
        ),
      ),
    );
  }
}
