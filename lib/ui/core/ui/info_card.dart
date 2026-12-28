import 'package:flutter/widgets.dart';

import '../themes/colors.dart';

enum InfoCardTone { info, warning }

/// What an [InfoCard] takes from the platform's design language. Each
/// platform theme builds one, so the card's layout stays shared.
class InfoCardStyle {
  const InfoCardStyle({
    required this.colors,
    required this.infoIcon,
    required this.warningIcon,
    required this.iconSize,
    required this.textStyle,
    required this.borderRadius,
  });

  /// Brand colours for the current brightness.
  final VosskenColors colors;
  final IconData infoIcon;
  final IconData warningIcon;
  final double iconSize;

  /// Takes the tone's colour on top.
  final TextStyle textStyle;
  final BorderRadius borderRadius;
}

/// Tinted card with an icon and a short message.
class InfoCard extends StatelessWidget {
  const InfoCard({
    super.key,
    required this.message,
    required this.style,
    this.tone = InfoCardTone.info,
  });

  final String message;
  final InfoCardStyle style;
  final InfoCardTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = style.colors;
    final (background, foreground, icon) = switch (tone) {
      InfoCardTone.info => (
        colors.infoContainer,
        colors.onInfoContainer,
        style.infoIcon,
      ),
      InfoCardTone.warning => (
        colors.warningContainer,
        colors.onWarningContainer,
        style.warningIcon,
      ),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: style.borderRadius,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Icon(icon, size: style.iconSize, color: foreground),
            Expanded(
              child: Text(
                message,
                style: style.textStyle.copyWith(color: foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
