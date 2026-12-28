import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../view_models/conflicts_viewmodel.dart';
import 'android/conflicts_screen_android.dart';
import 'ios/conflicts_screen_ios.dart';

/// Picks the page for the current phone. On desktop it is a dialog.
class ConflictsScreen extends StatelessWidget {
  const ConflictsScreen({super.key, required this.viewModel});

  final ConflictsViewModel viewModel;

  @override
  Widget build(BuildContext context) =>
      defaultTargetPlatform == TargetPlatform.iOS
      ? ConflictsScreenIos(viewModel: viewModel)
      : ConflictsScreenAndroid(viewModel: viewModel);
}
