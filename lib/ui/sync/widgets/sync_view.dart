import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../domain/models/sync/sync_phase.dart';
import '../../../l10n/l10n.dart';
import '../../core/ui/command_listener.dart';
import '../view_models/sync_password_viewmodel.dart';
import '../view_models/sync_viewmodel.dart';

/// What the platforms have in common on the page about sync. [builder] draws
/// the platform's look.
class SyncView extends StatefulWidget {
  const SyncView({
    super.key,
    required this.viewModel,
    required this.confirmTurnOff,
    required this.askPassword,
    required this.enterPin,
    required this.onError,
    required this.onMessage,
    required this.builder,
  });

  final SyncViewModel viewModel;

  /// Asks what happens to the copy on the server. Returns whether to delete
  /// it, or null to leave sync on.
  final Future<bool?> Function(BuildContext context) confirmTurnOff;

  /// Asks for the master password. Returns true once sync goes on.
  final Future<bool?> Function(BuildContext context, SyncPasswordReason reason)
  askPassword;

  /// Opens the page for the server's new pin.
  final void Function(BuildContext context) enterPin;
  final void Function(BuildContext context, Exception error) onError;

  /// Called with a message once something is done.
  final void Function(BuildContext context, String message) onMessage;
  final Widget Function(BuildContext context, SyncViewState view) builder;

  @override
  State<SyncView> createState() => SyncViewState();
}

class SyncViewState extends State<SyncView> {
  SyncViewModel get viewModel => widget.viewModel;

  VoidCallback? get syncNow =>
      viewModel.canSync ? () => unawaited(viewModel.syncNow.execute()) : null;

  /// What solves the problem that sync waits for. Null if there is none.
  ({String label, VoidCallback onPressed})? get solution {
    final l10n = context.l10n;
    return switch (viewModel.phase) {
      SyncPhase.loginNeeded => (
        label: l10n.syncEnterPassword,
        onPressed: () =>
            unawaited(_askPassword(SyncPasswordReason.loginNeeded)),
      ),
      SyncPhase.signedOut => (
        label: l10n.syncJoinAgain,
        onPressed: () => unawaited(_askPassword(SyncPasswordReason.signedOut)),
      ),
      SyncPhase.identityChanged => (
        label: l10n.serverPinEnterAction,
        onPressed: () => widget.enterPin(context),
      ),
      _ => null,
    };
  }

  Future<void> _askPassword(SyncPasswordReason reason) async {
    final isResumed = await widget.askPassword(context, reason);
    if (isResumed != true || !mounted) return;
    widget.onMessage(context, context.l10n.syncResumed);
  }

  void copyVaultId() => unawaited(viewModel.copyVaultId.execute());

  /// Null while it is turned off.
  VoidCallback? get turnOff =>
      viewModel.turnOff.running ? null : () => unawaited(_turnOff());

  Future<void> _turnOff() async {
    final deleteFromServer = await widget.confirmTurnOff(context);
    if (deleteFromServer == null || !mounted) return;
    await viewModel.turnOff.execute(deleteFromServer);
  }

  @override
  Widget build(BuildContext context) => CommandListener(
    command: viewModel.copyVaultId,
    onOk: (context, _) =>
        widget.onMessage(context, context.l10n.syncVaultIdCopied),
    onError: widget.onError,
    child: CommandListener(
      command: viewModel.turnOff,
      onError: widget.onError,
      child: ListenableBuilder(
        listenable: Listenable.merge([viewModel, viewModel.turnOff]),
        builder: (context, _) => widget.builder(context, this),
      ),
    ),
  );
}
