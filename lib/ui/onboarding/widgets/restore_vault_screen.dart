import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../view_models/restore_vault_viewmodel.dart';
import 'android/restore_vault_screen_android.dart';
import 'desktop/restore_vault_screen_desktop.dart';
import 'ios/restore_vault_screen_ios.dart';

/// Picks the Restore from a backup screen for the current platform.
class RestoreVaultScreen extends StatelessWidget {
  const RestoreVaultScreen({super.key, required this.viewModel});

  final RestoreVaultViewModel viewModel;

  @override
  Widget build(BuildContext context) => switch (defaultTargetPlatform) {
    TargetPlatform.iOS => RestoreVaultScreenIos(viewModel: viewModel),
    TargetPlatform.macOS ||
    TargetPlatform.linux ||
    TargetPlatform.windows => RestoreVaultScreenDesktop(viewModel: viewModel),
    _ => RestoreVaultScreenAndroid(viewModel: viewModel),
  };
}
