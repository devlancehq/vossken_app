import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';

/// Quiet link above a page's title that leads to the previous page.
class BackButtonDesktop extends StatelessWidget {
  const BackButtonDesktop({super.key, required this.onPressed, this.label});

  final VoidCallback onPressed;

  /// Names the previous page. Defaults to "Back".
  final String? label;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return ShadButton.ghost(
      height: 26,
      padding: EdgeInsets.zero,
      gap: 4,
      foregroundColor: theme.colorScheme.mutedForeground,
      hoverForegroundColor: theme.colorScheme.foreground,
      hoverBackgroundColor: const Color(0x00000000),
      textStyle: theme.textTheme.muted,
      leading: const Icon(LucideIcons.arrowLeft, size: 16),
      onPressed: onPressed,
      child: Flexible(
        child: Text(
          label ?? context.l10n.backAction,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
