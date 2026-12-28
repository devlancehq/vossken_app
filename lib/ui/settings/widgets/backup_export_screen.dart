import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../view_models/backup_export_viewmodel.dart';
import 'android/backup_export_screen_android.dart';
import 'ios/backup_export_screen_ios.dart';

/// Picks the Export a backup screen for the current phone. On desktop it is a
/// dialog.
class BackupExportScreen extends StatelessWidget {
  const BackupExportScreen({super.key, required this.viewModel});

  final BackupExportViewModel viewModel;

  @override
  Widget build(BuildContext context) =>
      defaultTargetPlatform == TargetPlatform.iOS
      ? BackupExportScreenIos(viewModel: viewModel)
      : BackupExportScreenAndroid(viewModel: viewModel);
}
