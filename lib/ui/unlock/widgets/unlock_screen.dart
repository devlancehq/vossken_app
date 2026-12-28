import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../view_models/unlock_viewmodel.dart';
import 'android/unlock_screen_android.dart';
import 'desktop/unlock_screen_desktop.dart';
import 'ios/unlock_screen_ios.dart';

/// Picks the Unlock screen for the current platform.
class UnlockScreen extends StatelessWidget {
  const UnlockScreen({super.key, required this.viewModel});

  final UnlockViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS => UnlockScreenIos(viewModel: viewModel),
      TargetPlatform.macOS ||
      TargetPlatform.linux ||
      TargetPlatform.windows => UnlockScreenDesktop(viewModel: viewModel),
      _ => UnlockScreenAndroid(viewModel: viewModel),
    };
  }
}
