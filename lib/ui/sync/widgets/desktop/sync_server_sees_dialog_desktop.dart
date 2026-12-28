import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/themes/colors.dart';
import '../../../core/themes/desktop_theme.dart';
import '../../../core/ui/desktop/dialog_desktop.dart';

/// Lists what a server learns about the vault and what it doesn't.
Future<void> showSyncServerSeesDialogDesktop(BuildContext context) =>
    showDialogDesktop<void>(
      context: context,
      barrierLabel: context.l10n.closeAction,
      builder: (context) => const _Dialog(),
    );

class _Dialog extends StatelessWidget {
  const _Dialog();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ShadDialog(
      title: Text(l10n.syncSetupSees),
      description: Text(l10n.syncSetupSeesLeadDesktop),
      closeIcon: const SizedBox.shrink(),
      actions: [
        ShadButton.outline(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.doneAction),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          _Section(
            icon: LucideIcons.eye,
            title: l10n.syncSetupCanSee,
            color: ShadTheme.of(context).colorScheme.mutedForeground,
            rows: [
              (LucideIcons.hash, l10n.syncSetupSeesIds),
              (LucideIcons.layers, l10n.syncSetupSeesRecords),
              (LucideIcons.clock, l10n.syncSetupSeesTimes),
              (LucideIcons.globe, l10n.syncSetupSeesIp),
            ],
          ),
          _Section(
            icon: LucideIcons.eyeOff,
            title: l10n.syncSetupNeverSees,
            color: context.vossken.success,
            rows: [
              (LucideIcons.tag, l10n.syncSetupNeverNames),
              (LucideIcons.rectangleEllipsis, l10n.syncSetupNeverFields),
              (LucideIcons.keyRound, l10n.syncSetupNeverKeys),
            ],
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.title,
    required this.color,
    required this.rows,
  });

  final IconData icon;
  final String title;
  final Color color;
  final List<(IconData, String)> rows;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Semantics(
          header: true,
          child: Row(
            spacing: 6,
            children: [
              Icon(icon, size: 14, color: color),
              Expanded(
                child: Text(
                  title,
                  style: DesktopTheme.captionStyle(
                    context,
                  ).copyWith(color: color, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: colors.border),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              for (final (index, (icon, text)) in rows.indexed) ...[
                if (index > 0) Container(height: 1, color: colors.border),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10.5,
                  ),
                  child: Row(
                    spacing: 12,
                    children: [
                      Icon(icon, size: 16, color: colors.mutedForeground),
                      Expanded(
                        child: Text(
                          text,
                          style: theme.textTheme.muted.copyWith(
                            color: colors.foreground,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
