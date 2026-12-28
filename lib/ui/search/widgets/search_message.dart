import 'package:flutter/widgets.dart';

/// Shown on phones while there are no results.
class SearchMessage extends StatelessWidget {
  const SearchMessage({
    super.key,
    required this.icon,
    this.title,
    this.titleStyle,
    required this.text,
    required this.textStyle,
  });

  final IconData icon;
  final String? title;
  final TextStyle? titleStyle;
  final String text;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(40, 72, 40, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Icon(icon, size: 48, color: textStyle?.color),
          if (title != null)
            Text(title, style: titleStyle, textAlign: TextAlign.center),
          Text(text, style: textStyle, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
