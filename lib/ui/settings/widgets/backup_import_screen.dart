import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../view_models/backup_import_viewmodel.dart';
import 'android/backup_import_screen_android.dart';
import 'desktop/backup_import_screen_desktop.dart';
import 'ios/backup_import_screen_ios.dart';

/// Picks the Import or restore screen for the current platform.
class BackupImportScreen extends StatelessWidget {
  const BackupImportScreen({super.key, required this.viewModel});

  final BackupImportViewModel viewModel;

  @override
  Widget build(BuildContext context) => switch (defaultTargetPlatform) {
    TargetPlatform.iOS => BackupImportScreenIos(viewModel: viewModel),
    TargetPlatform.macOS ||
    TargetPlatform.linux ||
    TargetPlatform.windows => BackupImportScreenDesktop(viewModel: viewModel),
    TargetPlatform.android ||
    TargetPlatform.fuchsia => BackupImportScreenAndroid(viewModel: viewModel),
  };
}
