import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../domain/models/sync/sync_device.dart';
import '../../../l10n/l10n.dart';
import '../../core/ui/command_listener.dart';
import '../view_models/devices_viewmodel.dart';
import 'devices_text.dart';

/// [label] is what a screen reader says.
typedef DeviceAction = ({String text, String label, VoidCallback? onPressed});

/// What the platforms have in common on the page with the devices. [builder]
/// draws the platform's look.
class DevicesView extends StatefulWidget {
  const DevicesView({
    super.key,
    required this.viewModel,
    required this.confirmSignOut,
    required this.askName,
    required this.changePassword,
    required this.onError,
    required this.onMessage,
    required this.builder,
  });

  final DevicesViewModel viewModel;

  /// Returns true to sign the device out.
  final Future<bool?> Function(BuildContext context, SyncDevice device)
  confirmSignOut;

  /// Returns the new name of this device, or null to keep it.
  final Future<String?> Function(BuildContext context, String name) askName;

  /// Returns true once the master password is changed.
  final Future<bool?> Function(BuildContext context) changePassword;
  final void Function(BuildContext context, Exception error) onError;
  final void Function(BuildContext context, String message) onMessage;
  final Widget Function(BuildContext context, DevicesViewState view) builder;

  @override
  State<DevicesView> createState() => DevicesViewState();
}

class DevicesViewState extends State<DevicesView> {
  DevicesViewModel get viewModel => widget.viewModel;

  void retry() => unawaited(viewModel.load.execute());

  /// The button of [device]. This device has none. It is disabled while a
  /// device is being signed out.
  DeviceAction? action(SyncDevice device) {
    if (device.thisDevice) return null;
    final l10n = context.l10n;
    final name = device.shownName(l10n);
    final isIdle = viewModel.signingOutId == null;
    return device.canSignOut
        ? (
            text: l10n.deviceSignOutAction,
            label: l10n.deviceSignOutLabel(name),
            onPressed: isIdle ? () => unawaited(_signOut(device)) : null,
          )
        : (
            text: l10n.deviceRemoveAction,
            label: l10n.deviceRemoveLabel(name),
            onPressed: isIdle
                ? () => unawaited(viewModel.remove.execute(device.deviceId))
                : null,
          );
  }

  Future<void> _signOut(SyncDevice device) async {
    final confirmed = await widget.confirmSignOut(context, device);
    if (confirmed != true || !mounted) return;
    await viewModel.signOut.execute(device.deviceId);
  }

  void rename() => unawaited(_rename());

  Future<void> _rename() async {
    final old = viewModel.thisDevice?.name ?? '';
    final name = await widget.askName(context, old);
    if (name == null || name == old || !mounted) return;
    await viewModel.rename.execute(name);
  }

  void changePassword() => unawaited(_changePassword());

  Future<void> _changePassword() async {
    final isChanged = await widget.changePassword(context);
    if (isChanged != true || !mounted) return;
    widget.onMessage(context, context.l10n.passwordChangeDone);
  }

  @override
  Widget build(BuildContext context) => CommandListener(
    command: viewModel.signOut,
    onOk: (context, _) =>
        widget.onMessage(context, context.l10n.deviceSignOutDone),
    onError: widget.onError,
    child: CommandListener(
      command: viewModel.remove,
      onError: widget.onError,
      child: CommandListener(
        command: viewModel.rename,
        onError: widget.onError,
        child: ListenableBuilder(
          listenable: viewModel,
          builder: (context, _) => widget.builder(context, this),
        ),
      ),
    ),
  );
}
