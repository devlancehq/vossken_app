import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/sync/sync_device.dart';
import '../../../../l10n/l10n.dart';
import '../device_name_form.dart';
import '../devices_text.dart';

/// Returns true to sign [device] out.
Future<bool?> showDeviceSignOutDialogAndroid(
  BuildContext context,
  SyncDevice device,
) => showDialog<bool>(
  context: context,
  builder: (context) {
    final l10n = context.l10n;
    return AlertDialog(
      icon: const Icon(Icons.logout),
      title: Text(device.signOutTitle(l10n), textAlign: TextAlign.center),
      scrollable: true,
      content: Text(l10n.deviceSignOutText),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancelAction),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.deviceSignOutAction),
        ),
      ],
    );
  },
);

/// Returns the new name of this device, or null to keep it.
Future<String?> showDeviceNameDialogAndroid(
  BuildContext context,
  String name,
) => showDialog<String>(
  context: context,
  builder: (context) => DeviceNameForm(
    name: name,
    builder: (context, form) {
      final l10n = context.l10n;
      return AlertDialog(
        title: Text(l10n.deviceRename),
        scrollable: true,
        content: Padding(
          // Room for the floating label.
          padding: const EdgeInsets.only(top: 8),
          child: TextField(
            controller: form.name,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            inputFormatters: form.formatters,
            onEditingComplete: form.submitFromKeyboard,
            decoration: InputDecoration(
              labelText: l10n.deviceNameLabel,
              helperText: l10n.syncSetupNameHelp,
              helperMaxLines: 4,
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: form.cancel, child: Text(l10n.cancelAction)),
          TextButton(onPressed: form.submit, child: Text(l10n.saveAction)),
        ],
      );
    },
  ),
);
