import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../l10n/l10n.dart';
import '../../core/ui/command_listener.dart';
import '../view_models/password_change_viewmodel.dart';

/// What the platforms have in common when the master password is changed.
/// Closes its route with true once it is done. [builder] draws the platform's
/// look.
class PasswordChangeForm extends StatefulWidget {
  const PasswordChangeForm({
    super.key,
    required this.viewModel,
    required this.onError,
    required this.builder,
  });

  final PasswordChangeViewModel viewModel;
  final void Function(BuildContext context, Exception error) onError;
  final Widget Function(BuildContext context, PasswordChangeFormState form)
  builder;

  @override
  State<PasswordChangeForm> createState() => PasswordChangeFormState();
}

class PasswordChangeFormState extends State<PasswordChangeForm> {
  final currentFocus = FocusNode();
  final nextFocus = FocusNode();
  final repeatFocus = FocusNode();

  PasswordChangeViewModel get viewModel => widget.viewModel;

  @override
  void dispose() {
    currentFocus.dispose();
    nextFocus.dispose();
    repeatFocus.dispose();
    super.dispose();
  }

  String? get currentError => viewModel.isCurrentWrong
      ? context.l10n.passwordChangeWrongCurrent
      : null;

  String? get nextError =>
      viewModel.isUnchanged ? context.l10n.passwordChangeUnchanged : null;

  String? get repeatError =>
      viewModel.repeatMismatch ? context.l10n.createVaultMismatch : null;

  bool get isBusy => viewModel.change.running;

  /// Null while something is missing or the password is being changed.
  VoidCallback? get submit => viewModel.canChange && !isBusy ? _submit : null;

  void _submit() {
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(viewModel.change.execute());
  }

  /// For the keyboard's button, which would close the keyboard otherwise.
  void submitFromKeyboard() => submit?.call();

  /// Null while the password is being changed.
  VoidCallback? get cancel =>
      isBusy ? null : () => Navigator.of(context).pop();

  void _onDone(BuildContext context, bool isChanged) {
    if (isChanged) return Navigator.of(context).pop(true);
    // The field can't take the focus before it is enabled again.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) currentFocus.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    return CommandListener(
      command: viewModel.change,
      onOk: _onDone,
      onError: widget.onError,
      child: ListenableBuilder(
        listenable: Listenable.merge([viewModel, viewModel.change]),
        builder: (context, _) => PopScope(
          canPop: !isBusy,
          child: widget.builder(context, this),
        ),
      ),
    );
  }
}
