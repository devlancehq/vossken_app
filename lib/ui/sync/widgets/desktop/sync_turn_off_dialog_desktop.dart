import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/ui/desktop/dialog_desktop.dart';

/// Asks what happens to the copy on the server. Returns whether to delete it,
/// or null to leave sync on.
Future<bool?> showSyncTurnOffDialogDesktop(BuildContext context) =>
    showDialogDesktop<bool>(
      context: context,
      barrierLabel: context.l10n.cancelAction,
      builder: (context) => const _Dialog(),
    );

class _Dialog extends StatefulWidget {
  const _Dialog();

  @override
  State<_Dialog> createState() => _DialogState();
}

class _DialogState extends State<_Dialog> {
  bool _deletes = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ShadDialog(
      title: Text(l10n.syncTurnOffTitle),
      description: Text(l10n.syncTurnOffTextDesktop),
      closeIcon: const SizedBox.shrink(),
      actions: [
        ShadButton.outline(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancelAction),
        ),
        ShadButton.raw(
          variant: _deletes
              ? ShadButtonVariant.destructive
              : ShadButtonVariant.primary,
          onPressed: () => Navigator.of(context).pop(_deletes),
          child: Text(
            _deletes ? l10n.syncTurnOffDeleteAction : l10n.syncTurnOff,
          ),
        ),
      ],
      child: ShadRadioGroup<bool>(
        initialValue: false,
        spacing: 14,
        onChanged: (value) => setState(() => _deletes = value ?? false),
        items: [
          ShadRadio(
            value: false,
            label: Text(l10n.syncTurnOffKeep),
            sublabel: Text(l10n.syncTurnOffKeepText),
          ),
          ShadRadio(
            value: true,
            label: Text(l10n.syncTurnOffDelete),
            sublabel: Text(l10n.syncTurnOffDeleteText),
          ),
        ],
      ),
    );
  }
}
