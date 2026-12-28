import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../themes/desktop_theme.dart';
import '../countdown_ring.dart';

/// Small ring with the seconds until a 2FA code changes beside it.
class CountdownDesktop extends StatelessWidget {
  const CountdownDesktop({
    super.key,
    required this.period,
    required this.seconds,
  });

  final int period;
  final int seconds;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return MergeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          CountdownRing(
            period: period,
            seconds: seconds,
            size: 16,
            strokeWidth: 2,
            color: colors.mutedForeground,
            trackColor: colors.border,
          ),
          ExcludeSemantics(
            child: Text(
              context.l10n.secondsLeft(seconds),
              style: DesktopTheme.captionStyle(context).copyWith(
                // Keeps its width while counting.
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
