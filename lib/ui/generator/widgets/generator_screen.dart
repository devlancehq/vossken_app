import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../view_models/generator_viewmodel.dart';
import 'android/generator_screen_android.dart';
import 'desktop/generator_screen_desktop.dart';
import 'ios/generator_screen_ios.dart';

class GeneratorScreen extends StatelessWidget {
  const GeneratorScreen({super.key, required this.viewModel});

  final GeneratorViewModel viewModel;

  @override
  Widget build(BuildContext context) => switch (defaultTargetPlatform) {
    TargetPlatform.iOS => GeneratorScreenIos(viewModel: viewModel),
    TargetPlatform.macOS ||
    TargetPlatform.linux ||
    TargetPlatform.windows => GeneratorScreenDesktop(viewModel: viewModel),
    TargetPlatform.android ||
    TargetPlatform.fuchsia => GeneratorScreenAndroid(viewModel: viewModel),
  };
}
