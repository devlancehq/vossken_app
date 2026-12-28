import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/ui/desktop/dialog_desktop.dart';
import '../open_vault.dart';

Future<void> showOpenVaultDialogDesktop(BuildContext context) {
  return showDialogDesktop<void>(
    context: context,
    barrierLabel: context.l10n.cancelAction,
    builder: (context) => const OpenVaultDialogDesktop(),
  );
}

class OpenVaultDialogDesktop extends StatelessWidget {
  const OpenVaultDialogDesktop({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ShadDialog(
      title: Text(l10n.openVaultTitle),
      description: Text(l10n.openVaultSubtitle),
      // Cancel closes the dialog already.
      closeIcon: const SizedBox.shrink(),
      actions: [
        ShadButton.outline(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancelAction),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          _Option(
            icon: LucideIcons.refreshCw,
            title: l10n.openVaultJoinTitle,
            subtitle: l10n.openVaultJoinSubtitle,
            onPressed: () => openVaultWith(context, Routes.joinVault),
          ),
          _Option(
            icon: LucideIcons.archiveRestore,
            title: l10n.openVaultRestoreTitle,
            subtitle: l10n.openVaultRestoreSubtitle,
            onPressed: () => openVaultWith(context, Routes.restoreVault),
          ),
        ],
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return ShadItem.outline(
      padding: const EdgeInsets.all(14),
      gap: 14,
      onPressed: onPressed,
      media: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(color: colors.muted, shape: BoxShape.circle),
        child: Icon(icon, size: 20, color: colors.foreground),
      ),
      title: Text(title),
      actions: Icon(
        LucideIcons.chevronRight,
        size: 16,
        color: colors.mutedForeground,
      ),
      // As the child, the text keeps the icon centred.
      child: ShadItemDescription(child: Text(subtitle)),
    );
  }
}
