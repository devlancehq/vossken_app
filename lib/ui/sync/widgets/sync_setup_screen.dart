import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../view_models/sync_setup_viewmodel.dart';
import 'android/sync_setup_screen_android.dart';
import 'desktop/sync_setup_screen_desktop.dart';
import 'ios/sync_setup_screen_ios.dart';

/// Picks the Turn on sync screen for the current platform.
class SyncSetupScreen extends StatelessWidget {
  const SyncSetupScreen({super.key, required this.viewModel});

  final SyncSetupViewModel viewModel;

  @override
  Widget build(BuildContext context) => switch (defaultTargetPlatform) {
    TargetPlatform.iOS => SyncSetupScreenIos(viewModel: viewModel),
    TargetPlatform.macOS ||
    TargetPlatform.linux ||
    TargetPlatform.windows => SyncSetupScreenDesktop(viewModel: viewModel),
    TargetPlatform.android ||
    TargetPlatform.fuchsia => SyncSetupScreenAndroid(viewModel: viewModel),
  };
}
