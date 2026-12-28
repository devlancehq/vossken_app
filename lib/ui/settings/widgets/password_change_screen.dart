import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../view_models/password_change_viewmodel.dart';
import 'android/password_change_screen_android.dart';
import 'ios/password_change_screen_ios.dart';

/// Picks the Change master password screen for the current phone. On desktop
/// it is a dialog.
class PasswordChangeScreen extends StatelessWidget {
  const PasswordChangeScreen({super.key, required this.viewModel});

  final PasswordChangeViewModel viewModel;

  @override
  Widget build(BuildContext context) =>
      defaultTargetPlatform == TargetPlatform.iOS
      ? PasswordChangeScreenIos(viewModel: viewModel)
      : PasswordChangeScreenAndroid(viewModel: viewModel);
}
