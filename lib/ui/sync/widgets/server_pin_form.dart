import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../l10n/l10n.dart';
import '../../core/ui/command_listener.dart';
import '../view_models/server_pin_viewmodel.dart';

/// What the platforms have in common when a server's new pin is entered.
/// [builder] draws the platform's look.
class ServerPinForm extends StatefulWidget {
  const ServerPinForm({
    super.key,
    required this.viewModel,
    required this.onDone,
    required this.onError,
    required this.builder,
  });

  final ServerPinViewModel viewModel;

  /// The pin is saved and sync goes on.
  final void Function(BuildContext context) onDone;
  final void Function(BuildContext context, Exception error) onError;
  final Widget Function(BuildContext context, ServerPinFormState form) builder;

  @override
  State<ServerPinForm> createState() => ServerPinFormState();
}

class ServerPinFormState extends State<ServerPinForm> {
  final pin = TextEditingController();
  final focus = FocusNode();

  ServerPinViewModel get viewModel => widget.viewModel;

  bool get isBusy => viewModel.save.running;

  VoidCallback? get submit => viewModel.canSave && !isBusy ? _submit : null;

  void _submit() {
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(viewModel.save.execute());
  }

  String? get error {
    final l10n = context.l10n;
    return switch (viewModel.problem) {
      null => null,
      ServerPinProblem.invalid => l10n.syncSetupInvalidPin,
      ServerPinProblem.wrong => l10n.serverPinWrong,
      ServerPinProblem.unreachable => l10n.syncServerUnreachable,
      ServerPinProblem.unsupportedServer => l10n.syncSetupUnsupported,
      ServerPinProblem.serverFailed => l10n.syncSetupServerFailed,
      ServerPinProblem.tooManyAttempts => l10n.syncSetupTooMany,
    };
  }

  void _onDone(BuildContext context, bool isSaved) {
    if (isSaved) return widget.onDone(context);
    // The field can't take the focus before it is enabled again.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) focus.requestFocus();
    });
  }

  @override
  void dispose() {
    pin.dispose();
    focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CommandListener(
    command: viewModel.save,
    onOk: _onDone,
    onError: widget.onError,
    child: ListenableBuilder(
      listenable: Listenable.merge([viewModel, viewModel.save]),
      builder: (context, _) => PopScope(
        canPop: !isBusy,
        child: AbsorbPointer(
          absorbing: isBusy,
          child: widget.builder(context, this),
        ),
      ),
    ),
  );
}
