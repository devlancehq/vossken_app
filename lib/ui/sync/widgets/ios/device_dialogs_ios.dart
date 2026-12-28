import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../domain/models/sync/sync_device.dart';
import '../../../../l10n/l10n.dart';
import '../device_name_form.dart';
import '../devices_text.dart';

/// Returns true to sign [device] out.
Future<bool?> showDeviceSignOutDialogIos(
  BuildContext context,
  SyncDevice device,
) => showCupertinoDialog<bool>(
  context: context,
  builder: (context) {
    final l10n = context.l10n;
    return CupertinoAlertDialog(
      title: Text(device.signOutTitle(l10n)),
      content: Text(l10n.deviceSignOutText),
      actions: [
        CupertinoDialogAction(
          isDefaultAction: true,
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancelAction),
        ),
        CupertinoDialogAction(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.deviceSignOutAction),
        ),
      ],
    );
  },
);

/// Returns the new name of this device, or null to keep it.
Future<String?> showDeviceNameDialogIos(BuildContext context, String name) =>
    showCupertinoDialog<String>(
      context: context,
      builder: (context) => DeviceNameForm(
        name: name,
        builder: (context, form) {
          final l10n = context.l10n;
          return CupertinoAlertDialog(
            title: Text(l10n.deviceRename),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.syncSetupNameHelp),
                const SizedBox(height: 16),
                MergeSemantics(
                  child: Semantics(
                    label: l10n.deviceNameLabel,
                    child: CupertinoTextField(
                      controller: form.name,
                      autofocus: true,
                      placeholder: l10n.deviceNameLabel,
                      padding: const EdgeInsets.all(8),
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      clearButtonMode: OverlayVisibilityMode.editing,
                      inputFormatters: form.formatters,
                      onEditingComplete: form.submitFromKeyboard,
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              CupertinoDialogAction(
                onPressed: form.cancel,
                child: Text(l10n.cancelAction),
              ),
              CupertinoDialogAction(
                isDefaultAction: true,
                onPressed: form.submit,
                child: Text(l10n.saveAction),
              ),
            ],
          );
        },
      ),
    );
