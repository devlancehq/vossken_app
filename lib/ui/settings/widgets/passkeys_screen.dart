import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../view_models/passkeys_viewmodel.dart';
import 'android/passkeys_screen_android.dart';
import 'desktop/passkeys_screen_desktop.dart';
import 'ios/passkeys_screen_ios.dart';

/// Picks the passkeys screen for the current platform.
class PasskeysScreen extends StatelessWidget {
  const PasskeysScreen({super.key, required this.viewModel});

  final PasskeysViewModel viewModel;

  @override
  Widget build(BuildContext context) => switch (defaultTargetPlatform) {
    TargetPlatform.iOS => PasskeysScreenIos(viewModel: viewModel),
    TargetPlatform.macOS ||
    TargetPlatform.linux ||
    TargetPlatform.windows => PasskeysScreenDesktop(viewModel: viewModel),
    TargetPlatform.android ||
    TargetPlatform.fuchsia => PasskeysScreenAndroid(viewModel: viewModel),
  };
}
