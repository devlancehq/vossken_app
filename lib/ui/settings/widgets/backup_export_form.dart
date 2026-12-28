import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../domain/models/backup/export_outcome.dart';
import '../../../l10n/l10n.dart';
import '../../core/ui/command_listener.dart';
import '../../core/ui/password_dialog_form.dart';
import '../view_models/backup_export_viewmodel.dart';

/// What the platforms have in common when a backup is exported. Closes its
/// route with the result once the file is saved. [builder] draws the
/// platform's look.
class BackupExportForm extends StatefulWidget {
  const BackupExportForm({
    super.key,
    required this.viewModel,
    required this.text,
    required this.action,
    required this.onError,
    required this.builder,
  });

  final BackupExportViewModel viewModel;
  final String text;
  final String action;
  final void Function(BuildContext context, Exception error) onError;
  final Widget Function(BuildContext context, PasswordDialogForm form) builder;

  @override
  State<BackupExportForm> createState() => _BackupExportFormState();
}

class _BackupExportFormState extends State<BackupExportForm>
    implements PasswordDialogForm {
  @override
  final focus = FocusNode();

  BackupExportViewModel get viewModel => widget.viewModel;

  @override
  void dispose() {
    focus.dispose();
    super.dispose();
  }

  void _submit() {
    focus.unfocus();
    unawaited(viewModel.export.execute());
  }

  void _onDone(BuildContext context, ExportOutcome? outcome) {
    switch (outcome) {
      case ExportSaved(:final result):
        Navigator.of(context).pop(result);
      case ExportCancelled():
        break;
      case null:
        // The field can't take the focus before it is enabled again.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) focus.requestFocus();
        });
    }
  }

  @override
  String get title => context.l10n.backupExportTitle;

  @override
  String get text => widget.text;

  @override
  String get action => widget.action;

  @override
  bool get obscured => viewModel.obscurePassword;

  @override
  void toggleObscured() => viewModel.toggleObscurePassword();

  @override
  void setPassword(String value) => viewModel.setPassword(value);

  @override
  String? get error =>
      viewModel.isPasswordWrong ? context.l10n.masterPasswordWrong : null;

  @override
  bool get isBusy => viewModel.export.running;

  @override
  VoidCallback? get submit => viewModel.canExport && !isBusy ? _submit : null;

  @override
  void submitFromKeyboard() => submit?.call();

  @override
  VoidCallback? get cancel =>
      isBusy ? null : () => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) => CommandListener(
    command: viewModel.export,
    onOk: _onDone,
    onError: widget.onError,
    child: ListenableBuilder(
      listenable: Listenable.merge([viewModel, viewModel.export]),
      builder: (context, _) => PopScope(
        canPop: !isBusy,
        child: widget.builder(context, this),
      ),
    ),
  );
}
