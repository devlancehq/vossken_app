import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/sync/sync_device.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/ui/desktop/dialog_desktop.dart';
import '../device_name_form.dart';
import '../devices_text.dart';
import 'sync_steps_desktop.dart';

/// Returns true to sign [device] out.
Future<bool?> showDeviceSignOutDialogDesktop(
  BuildContext context,
  SyncDevice device,
) => showDialogDesktop<bool>(
  context: context,
  barrierLabel: context.l10n.cancelAction,
  builder: (context) {
    final l10n = context.l10n;
    return ShadDialog(
      closeIcon: const SizedBox.shrink(),
      title: Text(device.signOutTitle(l10n)),
      description: Text(l10n.deviceSignOutText),
      // The buttons go below each other with large text.
      child: OverflowBar(
        alignment: MainAxisAlignment.end,
        overflowAlignment: OverflowBarAlignment.end,
        spacing: 8,
        overflowSpacing: 8,
        children: [
          ShadButton.outline(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancelAction),
          ),
          ShadButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.deviceSignOutAction),
          ),
        ],
      ),
    );
  },
);

/// Returns the new name of this computer, or null to keep it.
Future<String?> showDeviceNameDialogDesktop(
  BuildContext context,
  String name,
) => showDialogDesktop<String>(
  context: context,
  barrierLabel: context.l10n.cancelAction,
  builder: (context) => DeviceNameForm(
    name: name,
    builder: (context, form) {
      final l10n = context.l10n;
      return ShadDialog(
        closeIcon: const SizedBox.shrink(),
        title: Text(l10n.deviceRenameDesktop),
        actions: [
          ShadButton.outline(
            onPressed: form.cancel,
            child: Text(l10n.cancelAction),
          ),
          ShadButton(
            enabled: form.submit != null,
            onPressed: form.submit,
            child: Text(l10n.saveAction),
          ),
        ],
        child: SyncFieldDesktop(
          label: l10n.deviceNameLabel,
          controller: form.name,
          focusNode: form.focus,
          autofocus: true,
          inputFormatters: form.formatters,
          onChanged: (_) {},
          onSubmitted: form.submitFromKeyboard,
          help: l10n.syncSetupNameHelp,
          error: null,
        ),
      );
    },
  ),
);
