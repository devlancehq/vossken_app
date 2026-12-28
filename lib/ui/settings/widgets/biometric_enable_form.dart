import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../../domain/models/biometric/biometric_support.dart';
import '../../../l10n/l10n.dart';
import '../../core/biometric_text.dart';
import '../../core/ui/command_listener.dart';
import '../../core/ui/password_dialog_form.dart';
import '../view_models/biometric_enable_viewmodel.dart';

/// What the dialogs that turn on biometric unlock have in common. Closes its
/// route once it is on, or with the exception that no password can fix.
/// [builder] draws the platform's look.
class BiometricEnableForm extends StatefulWidget {
  const BiometricEnableForm({
    super.key,
    required this.kind,
    required this.builder,
  });

  final BiometricKind kind;
  final Widget Function(BuildContext context, PasswordDialogForm form) builder;

  @override
  State<BiometricEnableForm> createState() => _BiometricEnableFormState();
}

class _BiometricEnableFormState extends State<BiometricEnableForm>
    implements PasswordDialogForm {
  late final BiometricEnableViewModel viewModel;

  @override
  final focus = FocusNode();

  @override
  void initState() {
    super.initState();
    viewModel = BiometricEnableViewModel(
      biometricEnableUseCase: context.read(),
      autoLockRepository: context.read(),
    );
  }

  @override
  void dispose() {
    viewModel.dispose();
    focus.dispose();
    super.dispose();
  }

  @override
  String get title => context.l10n.biometricEnableTitle(widget.kind.name);

  @override
  String get text => context.l10n.biometricEnableText(widget.kind.name);

  @override
  String get action => context.l10n.continueAction;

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
  bool get isBusy => viewModel.enable.running;

  @override
  VoidCallback? get submit => viewModel.canEnable && !isBusy
      ? () => unawaited(
          viewModel.enable.execute(widget.kind.enablePrompt(context.l10n)),
        )
      : null;

  @override
  void submitFromKeyboard() => submit?.call();

  @override
  VoidCallback? get cancel =>
      isBusy ? null : () => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    return CommandListener(
      command: viewModel.enable,
      onOk: (context, isOn) =>
          isOn ? Navigator.of(context).pop() : focus.requestFocus(),
      onError: (context, error) => Navigator.of(context).pop(error),
      child: ListenableBuilder(
        listenable: Listenable.merge([viewModel, viewModel.enable]),
        builder: (context, _) => PopScope(
          canPop: !isBusy,
          child: widget.builder(context, this),
        ),
      ),
    );
  }
}
