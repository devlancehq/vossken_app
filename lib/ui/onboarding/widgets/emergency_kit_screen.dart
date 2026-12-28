import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../view_models/emergency_kit_viewmodel.dart';
import 'android/emergency_kit_screen_android.dart';
import 'desktop/emergency_kit_screen_desktop.dart';
import 'ios/emergency_kit_screen_ios.dart';

/// Picks the Emergency Kit screen for the current platform.
class EmergencyKitScreen extends StatelessWidget {
  const EmergencyKitScreen({super.key, required this.viewModel});

  final EmergencyKitViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS => EmergencyKitScreenIos(viewModel: viewModel),
      TargetPlatform.macOS || TargetPlatform.linux || TargetPlatform.windows =>
        EmergencyKitScreenDesktop(viewModel: viewModel),
      _ => EmergencyKitScreenAndroid(viewModel: viewModel),
    };
  }
}
