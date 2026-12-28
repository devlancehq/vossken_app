import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../view_models/settings_viewmodel.dart';
import 'android/settings_screen_android.dart';
import 'desktop/settings_screen_desktop.dart';
import 'ios/settings_screen_ios.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.viewModel});

  final SettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) => switch (defaultTargetPlatform) {
    TargetPlatform.iOS => SettingsScreenIos(viewModel: viewModel),
    TargetPlatform.macOS ||
    TargetPlatform.linux ||
    TargetPlatform.windows => SettingsScreenDesktop(viewModel: viewModel),
    TargetPlatform.android ||
    TargetPlatform.fuchsia => SettingsScreenAndroid(viewModel: viewModel),
  };
}
