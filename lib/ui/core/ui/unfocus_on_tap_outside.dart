import 'package:flutter/widgets.dart';

/// Removes focus from any text field below it when the user taps outside.
/// Flutter's default on mobile keeps the field focused for touch input.
///
/// Waits until the finger lifts: the closing keyboard moves what is above it,
/// and a button that moves away during a tap isn't pressed.
class UnfocusOnTapOutside extends StatelessWidget {
  const UnfocusOnTapOutside({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Actions(
      actions: {
        EditableTextTapUpOutsideIntent:
            CallbackAction<EditableTextTapUpOutsideIntent>(
              onInvoke: (intent) {
                intent.focusNode.unfocus();
                return null;
              },
            ),
      },
      child: child,
    );
  }
}
