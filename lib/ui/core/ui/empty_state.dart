import 'package:flutter/widgets.dart';

/// Icon, title, text and a button in the middle of a card.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.titleStyle,
    required this.text,
    required this.textStyle,
    required this.button,
    this.spacing = 16,
  });

  final Widget icon;
  final String title;
  final TextStyle titleStyle;
  final String text;
  final TextStyle textStyle;
  final Widget button;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: spacing,
      children: [
        icon,
        Text(title, style: titleStyle, textAlign: TextAlign.center),
        Text(text, style: textStyle, textAlign: TextAlign.center),
        // Large text can need more room than there is.
        FittedBox(fit: BoxFit.scaleDown, child: button),
      ],
    );
  }
}
