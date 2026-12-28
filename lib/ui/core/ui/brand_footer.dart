import 'package:flutter/widgets.dart';

/// "Devlance / Vossken" at the end of a screen.
class BrandFooter extends StatelessWidget {
  const BrandFooter({super.key, required this.style, required this.nameColor});

  final TextStyle style;

  /// Colour of the app's name.
  final Color nameColor;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: 'Devlance  /  ',
        children: [
          TextSpan(
            text: 'Vossken',
            style: TextStyle(color: nameColor),
          ),
        ],
      ),
      style: style,
      textAlign: TextAlign.center,
    );
  }
}
