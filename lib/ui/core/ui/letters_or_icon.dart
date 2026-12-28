import 'package:flutter/widgets.dart';

/// [letters] in the middle of a circle or tile, or [icon] when there are none.
class LettersOrIcon extends StatelessWidget {
  const LettersOrIcon({
    super.key,
    required this.letters,
    required this.style,
    required this.icon,
    required this.iconSize,
    required this.color,
  });

  final String? letters;
  final TextStyle? style;
  final IconData icon;
  final double iconSize;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final letters = this.letters;
    if (letters == null) return Icon(icon, size: iconSize, color: color);
    // The title next to it says more.
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              letters,
              maxLines: 1,
              // Keeps its size, like an icon.
              textScaler: TextScaler.noScaling,
              style: (style ?? const TextStyle()).copyWith(color: color),
            ),
          ),
        ),
      ),
    );
  }
}
