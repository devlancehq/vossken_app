import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/ui/desktop/dialog_desktop.dart';
import '../../../core/ui/desktop/grouped_list_desktop.dart';
import '../field_text.dart';

/// Tells how a passkey gets into the vault, or that the system is too old.
Future<void> showPasskeyInfoDialogDesktop(
  BuildContext context, {
  String? systemWithoutPasskeys,
}) => showDialogDesktop<void>(
  context: context,
  barrierLabel: context.l10n.closeAction,
  builder: (context) => _Dialog(systemWithoutPasskeys),
);

class _Dialog extends StatelessWidget {
  const _Dialog(this.systemWithoutPasskeys);

  final String? systemWithoutPasskeys;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ShadDialog(
      constraints: const BoxConstraints(maxWidth: 512),
      title: Text(l10n.passkeyInfoTitle),
      description: Text(l10n.passkeyInfoText),
      closeIcon: const SizedBox.shrink(),
      actions: [
        ShadButton.outline(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.doneAction),
        ),
      ],
      child: GroupedListDesktop(
        children: [
          if (systemWithoutPasskeys case final version?)
            GroupedRowDesktop(
              icon: LucideIcons.info,
              title: l10n.passkeysUnsupported,
              details: l10n.passkeysUnsupportedTextMacos(version),
            )
          else
            for (final (index, (title, text)) in passkeySteps(l10n).indexed)
              GroupedRowDesktop(
                icon: LucideIcons.circle,
                letters: '${index + 1}',
                title: title,
                details: text,
              ),
        ],
      ),
    );
  }
}
