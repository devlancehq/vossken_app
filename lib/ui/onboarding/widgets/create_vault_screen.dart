import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../view_models/create_vault_viewmodel.dart';
import 'android/create_vault_screen_android.dart';
import 'desktop/create_vault_screen_desktop.dart';
import 'ios/create_vault_screen_ios.dart';

/// Picks the Create vault screen for the current platform.
class CreateVaultScreen extends StatelessWidget {
  const CreateVaultScreen({super.key, required this.viewModel});

  final CreateVaultViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS => CreateVaultScreenIos(viewModel: viewModel),
      TargetPlatform.macOS ||
      TargetPlatform.linux ||
      TargetPlatform.windows => CreateVaultScreenDesktop(viewModel: viewModel),
      _ => CreateVaultScreenAndroid(viewModel: viewModel),
    };
  }
}
