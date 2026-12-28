import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../view_models/join_vault_viewmodel.dart';
import 'android/join_vault_screen_android.dart';
import 'desktop/join_vault_screen_desktop.dart';
import 'ios/join_vault_screen_ios.dart';

/// Picks the Join a synced vault screen for the current platform.
class JoinVaultScreen extends StatelessWidget {
  const JoinVaultScreen({super.key, required this.viewModel});

  final JoinVaultViewModel viewModel;

  @override
  Widget build(BuildContext context) => switch (defaultTargetPlatform) {
    TargetPlatform.iOS => JoinVaultScreenIos(viewModel: viewModel),
    TargetPlatform.macOS ||
    TargetPlatform.linux ||
    TargetPlatform.windows => JoinVaultScreenDesktop(viewModel: viewModel),
    TargetPlatform.android ||
    TargetPlatform.fuchsia => JoinVaultScreenAndroid(viewModel: viewModel),
  };
}
