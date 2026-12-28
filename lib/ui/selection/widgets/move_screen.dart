import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../view_models/move_viewmodel.dart';
import 'android/move_screen_android.dart';
import 'ios/move_screen_ios.dart';

/// Lets the user pick a folder and moves the selection there. Closes with what
/// was moved. On desktop it is a dialog instead.
class MoveScreen extends StatelessWidget {
  const MoveScreen({super.key, required this.viewModel});

  final MoveViewModel viewModel;

  @override
  Widget build(BuildContext context) =>
      defaultTargetPlatform == TargetPlatform.iOS
      ? MoveScreenIos(viewModel: viewModel)
      : MoveScreenAndroid(viewModel: viewModel);
}
