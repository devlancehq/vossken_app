import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../view_models/secret_key_viewmodel.dart';
import 'android/secret_key_screen_android.dart';
import 'desktop/secret_key_screen_desktop.dart';
import 'ios/secret_key_screen_ios.dart';

/// Picks the Secret Key screen for the current platform.
class SecretKeyScreen extends StatelessWidget {
  const SecretKeyScreen({super.key, required this.viewModel});

  final SecretKeyViewModel viewModel;

  @override
  Widget build(BuildContext context) => switch (defaultTargetPlatform) {
    TargetPlatform.iOS => SecretKeyScreenIos(viewModel: viewModel),
    TargetPlatform.macOS ||
    TargetPlatform.linux ||
    TargetPlatform.windows => SecretKeyScreenDesktop(viewModel: viewModel),
    TargetPlatform.android ||
    TargetPlatform.fuchsia => SecretKeyScreenAndroid(viewModel: viewModel),
  };
}
