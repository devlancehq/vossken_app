import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../view_models/import_foreign_viewmodel.dart';
import 'android/import_foreign_screen_android.dart';
import 'desktop/import_foreign_screen_desktop.dart';
import 'ios/import_foreign_screen_ios.dart';

/// Picks the Import from another app screen for the current platform.
class ImportForeignScreen extends StatelessWidget {
  const ImportForeignScreen({
    super.key,
    required this.viewModel,
    required this.onOpenFolder,
  });

  final ImportForeignViewModel viewModel;
  final void Function(String id) onOpenFolder;

  @override
  Widget build(BuildContext context) => switch (defaultTargetPlatform) {
    TargetPlatform.iOS => ImportForeignScreenIos(
      viewModel: viewModel,
      onOpenFolder: onOpenFolder,
    ),
    TargetPlatform.macOS ||
    TargetPlatform.linux ||
    TargetPlatform.windows => ImportForeignScreenDesktop(
      viewModel: viewModel,
      onOpenFolder: onOpenFolder,
    ),
    TargetPlatform.android ||
    TargetPlatform.fuchsia => ImportForeignScreenAndroid(
      viewModel: viewModel,
      onOpenFolder: onOpenFolder,
    ),
  };
}
