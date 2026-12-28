import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../view_models/server_pin_viewmodel.dart';
import 'android/server_pin_screen_android.dart';
import 'desktop/server_pin_screen_desktop.dart';
import 'ios/server_pin_screen_ios.dart';

/// Picks the page for the current platform.
class ServerPinScreen extends StatelessWidget {
  const ServerPinScreen({super.key, required this.viewModel});

  final ServerPinViewModel viewModel;

  @override
  Widget build(BuildContext context) => switch (defaultTargetPlatform) {
    TargetPlatform.iOS => ServerPinScreenIos(viewModel: viewModel),
    TargetPlatform.macOS ||
    TargetPlatform.linux ||
    TargetPlatform.windows => ServerPinScreenDesktop(viewModel: viewModel),
    TargetPlatform.android ||
    TargetPlatform.fuchsia => ServerPinScreenAndroid(viewModel: viewModel),
  };
}
