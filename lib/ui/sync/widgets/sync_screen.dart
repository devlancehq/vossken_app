import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../view_models/sync_viewmodel.dart';
import 'android/sync_screen_android.dart';
import 'desktop/sync_screen_desktop.dart';
import 'ios/sync_screen_ios.dart';

/// Picks the Sync screen for the current platform.
class SyncScreen extends StatelessWidget {
  const SyncScreen({super.key, required this.viewModel});

  final SyncViewModel viewModel;

  @override
  Widget build(BuildContext context) => switch (defaultTargetPlatform) {
    TargetPlatform.iOS => SyncScreenIos(viewModel: viewModel),
    TargetPlatform.macOS ||
    TargetPlatform.linux ||
    TargetPlatform.windows => SyncScreenDesktop(viewModel: viewModel),
    TargetPlatform.android ||
    TargetPlatform.fuchsia => SyncScreenAndroid(viewModel: viewModel),
  };
}
