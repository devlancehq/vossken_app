import 'package:flutter/widgets.dart';

/// Small text after an icon that explains something on a page. Takes as many
/// lines as it needs.
class IconNote extends StatelessWidget {
  const IconNote({
    super.key,
    required this.icon,
    required this.text,
    required this.style,
  });

  final IconData icon;
  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Icon(icon, size: 18, color: style?.color),
        Expanded(child: Text(text, style: style)),
      ],
    ),
  );
}
