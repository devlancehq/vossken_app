import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../l10n/l10n.dart';
import '../../core/emergency_kit_pdf.dart';
import '../../core/ui/command_listener.dart';
import '../../core/ui/password_dialog_form.dart';
import '../view_models/secret_key_viewmodel.dart';

/// What the platforms have in common when the Secret Key is shown again.
/// [builder] draws the platform's look.
class SecretKeyView extends StatefulWidget {
  const SecretKeyView({
    super.key,
    required this.viewModel,
    required this.confirm,
    required this.onError,
    this.onCopied,
    required this.builder,
  });

  final SecretKeyViewModel viewModel;

  /// Opens a dialog with a [SecretKeyConfirmForm]. Returns what went wrong, or
  /// null.
  final Future<Exception?> Function(
    BuildContext context,
    SecretKeyViewModel viewModel,
  )
  confirm;
  final void Function(BuildContext context, Exception error) onError;
  final VoidCallback? onCopied;
  final Widget Function(BuildContext context, SecretKeyViewState view) builder;

  @override
  State<SecretKeyView> createState() => SecretKeyViewState();
}

class SecretKeyViewState extends State<SecretKeyView> {
  SecretKeyViewModel get viewModel => widget.viewModel;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Another section or page covers this one, which stays alive below.
    if (TickerMode.valuesOf(context).enabled) return;
    // Listeners can't be told during a build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) viewModel.hide();
    });
  }

  Future<void> show() async {
    viewModel.startConfirming();
    final error = await widget.confirm(context, viewModel);
    if (error != null && mounted) widget.onError(context, error);
  }

  void copy() => unawaited(viewModel.copy.execute());

  /// Null while the PDF is being saved.
  VoidCallback? get savePdf => viewModel.savePdf.running
      ? null
      : () => unawaited(
          viewModel.savePdf.execute(emergencyKitPdf(context.l10n)),
        );

  @override
  Widget build(BuildContext context) => CommandListener(
    command: viewModel.copy,
    onOk: (_, _) => widget.onCopied?.call(),
    onError: widget.onError,
    child: CommandListener(
      command: viewModel.savePdf,
      onError: widget.onError,
      child: ListenableBuilder(
        listenable: Listenable.merge([viewModel, viewModel.savePdf]),
        builder: (context, _) => widget.builder(context, this),
      ),
    ),
  );
}

/// Asks for the master password before the Secret Key is shown. Closes its
/// route once it is, or with the exception that no password can fix.
class SecretKeyConfirmForm extends StatefulWidget {
  const SecretKeyConfirmForm({
    super.key,
    required this.viewModel,
    required this.builder,
  });

  final SecretKeyViewModel viewModel;
  final Widget Function(BuildContext context, PasswordDialogForm form) builder;

  @override
  State<SecretKeyConfirmForm> createState() => _SecretKeyConfirmFormState();
}

class _SecretKeyConfirmFormState extends State<SecretKeyConfirmForm>
    implements PasswordDialogForm {
  SecretKeyViewModel get _viewModel => widget.viewModel;

  @override
  final focus = FocusNode();

  @override
  void dispose() {
    focus.dispose();
    super.dispose();
  }

  @override
  String get title => context.l10n.secretKeyConfirmTitle;

  @override
  String get text => context.l10n.secretKeyConfirmText;

  @override
  String get action => context.l10n.secretKeyConfirmAction;

  @override
  bool get obscured => _viewModel.obscurePassword;

  @override
  void toggleObscured() => _viewModel.toggleObscurePassword();

  @override
  void setPassword(String value) => _viewModel.setPassword(value);

  @override
  String? get error =>
      _viewModel.isPasswordWrong ? context.l10n.masterPasswordWrong : null;

  @override
  bool get isBusy => _viewModel.show.running;

  @override
  VoidCallback? get submit => _viewModel.canShow && !isBusy
      ? () => unawaited(_viewModel.show.execute())
      : null;

  @override
  void submitFromKeyboard() => submit?.call();

  @override
  VoidCallback? get cancel =>
      isBusy ? null : () => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) => CommandListener(
    command: _viewModel.show,
    onOk: (context, isShown) =>
        isShown ? Navigator.of(context).pop() : focus.requestFocus(),
    onError: (context, error) => Navigator.of(context).pop(error),
    child: ListenableBuilder(
      listenable: Listenable.merge([_viewModel, _viewModel.show]),
      builder: (context, _) => PopScope(
        canPop: !isBusy,
        child: widget.builder(context, this),
      ),
    ),
  );
}
