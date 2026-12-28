import 'package:flutter/widgets.dart';

/// Card at the top of a list with something the user should know.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.icon,
    required this.message,
    required this.textStyle,
    required this.color,
    required this.borderRadius,
    required this.actions,
  });

  /// Usually an icon in a circle.
  final Widget icon;
  final String message;
  final TextStyle textStyle;
  final Color color;
  final double borderRadius;

  /// Text buttons in the platform's style.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                icon,
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: Text(message, style: textStyle),
                  ),
                ),
              ],
            ),
            Wrap(alignment: WrapAlignment.end, spacing: 8, children: actions),
          ],
        ),
      ),
    );
  }
}
