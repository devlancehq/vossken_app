import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'android/welcome_screen_android.dart';
import 'desktop/welcome_screen_desktop.dart';
import 'ios/welcome_screen_ios.dart';

/// Picks the Welcome screen for the current platform.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS => WelcomeScreenIos(),
      TargetPlatform.macOS ||
      TargetPlatform.linux ||
      TargetPlatform.windows => WelcomeScreenDesktop(),
      _ => WelcomeScreenAndroid(),
    };
  }
}
