import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../../domain/models/item/field_draft.dart';
import '../../../domain/models/item/field_kind.dart';
import '../../../domain/models/scan/scan_prompt.dart';
import '../../../l10n/l10n.dart';
import '../../core/field_values.dart';
import '../../core/ui/masked_text_controller.dart';
import '../view_models/field_edit_viewmodel.dart';
import 'field_text.dart';

/// How a [FieldForm] was closed. Null if it was cancelled.
sealed class FieldFormResult {
  const FieldFormResult();
}

class FieldFormSaved extends FieldFormResult {
  const FieldFormSaved(this.draft);

  final FieldDraft draft;
}

class FieldFormRemoved extends FieldFormResult {
  const FieldFormRemoved();
}

/// The user wants to choose another kind.
class FieldFormBack extends FieldFormResult {
  const FieldFormBack();
}

/// What the forms for one field have in common. Closes its route with a
/// [FieldFormResult]. [builder] draws the platform's look.
class FieldForm extends StatefulWidget {
  const FieldForm({
    super.key,
    required this.kind,
    required this.draft,
    this.startsToday = false,
    required this.builder,
  });

  final FieldKind kind;

  /// Null for a new field.
  final FieldDraft? draft;

  /// A new date is today's. For pickers that always show a date.
  final bool startsToday;
  final Widget Function(BuildContext context, FieldFormState form) builder;

  @override
  State<FieldForm> createState() => FieldFormState();
}

class FieldFormState extends State<FieldForm> {
  late final FieldEditViewModel viewModel;
  late final TextEditingController label;
  late final TextEditingController value;

  /// On the value, or the first of several.
  final valueFocus = FocusNode();
  bool _isSetUp = false;

  FieldKind get kind => widget.kind;

  /// The chosen date, if the value is one.
  DateTime? get date => DateTime.tryParse(viewModel.value);

  String get title {
    final l10n = context.l10n;
    final name = kind.inText(l10n);
    return viewModel.isNew
        ? l10n.fieldNewTitle(name)
        : l10n.fieldEditTitle(name);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isSetUp) return;
    _isSetUp = true;
    viewModel = FieldEditViewModel(
      autoLockRepository: context.read(),
      keyFileRepository: context.read(),
      clipboardRepository: context.read(),
      wordListRepository: context.read(),
      itemRepository: context.read(),
      scanQrUseCase: context.read(),
      kind: kind,
      defaultLabel: kind.title(context.l10n),
      initial: widget.draft,
    );
    if (kind == FieldKind.date && widget.startsToday && viewModel.isNew) {
      viewModel.setValue(dateValue(DateTime.now()));
    }
    label = TextEditingController(text: viewModel.label);
    value = kind == FieldKind.key
        ? MaskedTextController(text: _shownValue)
        : TextEditingController(text: _shownValue);
  }

  @override
  void dispose() {
    viewModel.dispose();
    label.dispose();
    value.dispose();
    valueFocus.dispose();
    super.dispose();
  }

  String get _shownValue =>
      kind == FieldKind.date ? formatDate(viewModel.value) : viewModel.value;

  void setDate(DateTime date) {
    viewModel.setValue(dateValue(date));
    value.text = _shownValue;
  }

  void toggleObscured() {
    viewModel.toggleObscured();
    if (value case final MaskedTextController value) {
      value.obscured = viewModel.obscured;
    }
  }

  Future<void> pickFile() async {
    FocusManager.instance.primaryFocus?.unfocus();
    await viewModel.pickFile.execute();
    if (mounted && viewModel.file != null) value.clear();
  }

  void removeFile() {
    viewModel.removeFile();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) valueFocus.requestFocus();
    });
  }

  void pasteWords() {
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(viewModel.words?.paste.execute());
  }

  /// Scans a setup key with the camera.
  Future<void> scan() {
    final l10n = context.l10n;
    return _scan(
      () => viewModel.totp!.scan.execute(
        ScanPrompt(
          title: l10n.scanTitle,
          hint: l10n.scanTotpHint,
          details: l10n.scanTotpDetails,
          close: l10n.cancelAction,
          instead: l10n.scanTotpInstead,
          torch: l10n.scanTorch,
          hidden: l10n.errorScreenCaptured,
        ),
      ),
    );
  }

  Future<void> scanScreen() => _scan(viewModel.totp!.scanScreen.execute);

  Future<void> scanImage() => _scan(viewModel.totp!.scanImage.execute);

  Future<void> _scan(Future<void> Function() scan) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await scan();
    if (!mounted) return;
    value.text = viewModel.value;
    // Nothing was scanned, so the key is typed or pasted.
    if (viewModel.value.isEmpty && viewModel.totp?.scanError == null) {
      valueFocus.requestFocus();
    }
  }

  /// Takes the password that [showGenerator] ends with, if any.
  Future<void> generate(
    Future<String?> Function(BuildContext context) showGenerator,
  ) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final password = await showGenerator(context);
    if (password == null || !mounted) return;
    viewModel.setValue(password);
    value.text = password;
  }

  /// Does nothing while the field isn't complete.
  void submit() {
    if (viewModel.canSubmit) {
      _close(FieldFormSaved(viewModel.draft));
    } else {
      viewModel.totp?.showWrongKey();
    }
  }

  void back() => _close(const FieldFormBack());
  void remove() => _close(const FieldFormRemoved());
  void cancel() => _close(null);

  void _close(FieldFormResult? result) => Navigator.of(context).pop(result);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) => widget.builder(context, this),
    );
  }
}
