import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../view_models/conflict_viewmodel.dart';
import 'android/conflict_screen_android.dart';
import 'ios/conflict_screen_ios.dart';

/// Picks the page for the current phone. On desktop it is a dialog.
class ConflictScreen extends StatelessWidget {
  const ConflictScreen({super.key, required this.viewModel});

  final ConflictViewModel viewModel;

  @override
  Widget build(BuildContext context) =>
      defaultTargetPlatform == TargetPlatform.iOS
      ? ConflictScreenIos(viewModel: viewModel)
      : ConflictScreenAndroid(viewModel: viewModel);
}
