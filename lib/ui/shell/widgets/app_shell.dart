import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../vault/view_models/vault_viewmodel.dart';
import 'android/app_shell_android.dart';
import 'desktop/app_shell_desktop.dart';
import 'ios/app_shell_ios.dart';

/// The main navigation around the vault, the generator and the settings.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.viewModel,
    required this.navigationShell,
  });

  /// Feeds the folder tree on desktop.
  final VaultViewModel viewModel;
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) => switch (defaultTargetPlatform) {
    TargetPlatform.iOS => AppShellIos(navigationShell: navigationShell),
    TargetPlatform.macOS ||
    TargetPlatform.linux ||
    TargetPlatform.windows => AppShellDesktop(
      viewModel: viewModel,
      navigationShell: navigationShell,
    ),
    _ => AppShellAndroid(navigationShell: navigationShell),
  };
}
