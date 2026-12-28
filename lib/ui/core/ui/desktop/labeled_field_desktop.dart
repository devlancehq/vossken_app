import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../themes/desktop_theme.dart';

/// An input with its label above and an optional error below. [child] tells
/// screen readers the label itself.
class LabeledFieldDesktop extends StatelessWidget {
  const LabeledFieldDesktop({
    super.key,
    required this.label,
    this.error,
    this.help,
    required this.child,
  });

  final String label;
  final String? error;

  /// Shown below while there is no [error].
  final String? help;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final error = this.error;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: theme.textTheme.small.copyWith(
              color: error == null ? colors.foreground : colors.destructive,
            ),
          ),
        ),
        child,
        if (error == null && help != null)
          Text(
            help!,
            style: DesktopTheme.captionStyle(context),
          ),
        if (error != null)
          Semantics(
            liveRegion: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                // Centred on the first line.
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(
                    LucideIcons.circleAlert,
                    size: 16,
                    color: colors.destructive,
                  ),
                ),
                Expanded(
                  child: Text(
                    error,
                    style: theme.textTheme.small.copyWith(
                      color: colors.destructive,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
