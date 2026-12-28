import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Icon button for a field, such as show or copy, with its name as tooltip.
class ActionButtonDesktop extends StatelessWidget {
  const ActionButtonDesktop({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return ShadTooltip(
      builder: (context) => Text(label),
      child: Semantics(
        label: label,
        child: ShadIconButton.ghost(
          width: 36,
          height: 36,
          foregroundColor: colors.mutedForeground,
          hoverForegroundColor: colors.foreground,
          icon: Icon(icon, size: 16),
          onPressed: onPressed,
        ),
      ),
    );
  }
}
