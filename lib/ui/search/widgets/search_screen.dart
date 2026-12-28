import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../view_models/search_viewmodel.dart';
import 'android/search_screen_android.dart';
import 'ios/search_screen_ios.dart';

/// The search as a screen of its own. On desktop it is a dialog instead.
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key, required this.viewModel});

  final SearchViewModel viewModel;

  @override
  Widget build(BuildContext context) =>
      defaultTargetPlatform == TargetPlatform.iOS
      ? SearchScreenIos(viewModel: viewModel)
      : SearchScreenAndroid(viewModel: viewModel);
}
