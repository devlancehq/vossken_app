import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../selection/widgets/selection_page.dart';
import '../view_models/vault_viewmodel.dart';
import 'android/vault_screen_android.dart';
import 'desktop/vault_screen_desktop.dart';
import 'ios/vault_screen_ios.dart';

/// Picks the vault home for the current platform.
class VaultScreen extends StatelessWidget {
  const VaultScreen({super.key, required this.viewModel});

  final VaultViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final listenable = Listenable.merge([viewModel, viewModel.load]);
    return switch (defaultTargetPlatform) {
      TargetPlatform.macOS ||
      TargetPlatform.linux ||
      TargetPlatform.windows => ListenableBuilder(
        listenable: listenable,
        builder: (context, _) => VaultScreenDesktop(viewModel: viewModel),
      ),
      _ => SelectionPage(
        selection: viewModel.selection,
        listenable: listenable,
        builder: (context, actions) =>
            defaultTargetPlatform == TargetPlatform.iOS
            ? VaultScreenIos(viewModel: viewModel, actions: actions)
            : VaultScreenAndroid(viewModel: viewModel, actions: actions),
      ),
    };
  }
}
