import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../view_models/devices_viewmodel.dart';
import 'android/devices_screen_android.dart';
import 'desktop/devices_screen_desktop.dart';
import 'ios/devices_screen_ios.dart';

/// Picks the page for the current platform.
class DevicesScreen extends StatelessWidget {
  const DevicesScreen({super.key, required this.viewModel});

  final DevicesViewModel viewModel;

  @override
  Widget build(BuildContext context) => switch (defaultTargetPlatform) {
    TargetPlatform.iOS => DevicesScreenIos(viewModel: viewModel),
    TargetPlatform.macOS ||
    TargetPlatform.linux ||
    TargetPlatform.windows => DevicesScreenDesktop(viewModel: viewModel),
    TargetPlatform.android ||
    TargetPlatform.fuchsia => DevicesScreenAndroid(viewModel: viewModel),
  };
}
