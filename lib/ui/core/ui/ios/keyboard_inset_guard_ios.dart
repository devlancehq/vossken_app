import 'package:flutter/widgets.dart';

/// Treats an impossible keyboard height as no keyboard.
///
/// When the app is busy just before the keyboard opens or closes, Flutter can
/// report a height far below zero or far above the screen for a frame, which
/// breaks the layout.
class KeyboardInsetGuardIos extends StatelessWidget {
  const KeyboardInsetGuardIos({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final bottom = media.viewInsets.bottom;
    final isPossible = bottom >= 0 && bottom <= media.size.height;
    // Always in the tree, so that the state below it is kept.
    return MediaQuery(
      data: isPossible
          ? media
          : media.copyWith(
              viewInsets: media.viewInsets.copyWith(bottom: 0),
              padding: media.padding.copyWith(
                bottom: media.viewPadding.bottom,
              ),
            ),
      child: child,
    );
  }
}
