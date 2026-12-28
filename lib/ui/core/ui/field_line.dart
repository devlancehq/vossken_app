import 'package:flutter/widgets.dart';

/// A field's icon, text and buttons side by side. The icon and the buttons
/// stay next to the first lines when the text is long.
class FieldLine extends StatelessWidget {
  const FieldLine({
    super.key,
    required this.height,
    required this.gap,
    required this.icon,
    required this.text,
    required this.trailing,
  });

  /// The height with a short text. The padding of [text] centers it in this
  /// height, so that the text starts in the same place whatever its length.
  final double height;

  /// The space between the icon and the text.
  final double gap;
  final Widget icon;
  final Widget text;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        height: height,
        child: Center(child: icon),
      ),
      SizedBox(width: gap),
      Expanded(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: 1,
            child: text,
          ),
        ),
      ),
      SizedBox(
        height: height,
        child: Row(mainAxisSize: MainAxisSize.min, children: trailing),
      ),
    ],
  );
}
