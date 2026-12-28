import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../selection/widgets/selection_page.dart';
import '../view_models/all_items_viewmodel.dart';
import 'android/all_items_screen_android.dart';
import 'ios/all_items_screen_ios.dart';

/// All items as a screen of its own. On desktop they are part of the vault
/// screen instead.
class AllItemsScreen extends StatelessWidget {
  const AllItemsScreen({super.key, required this.viewModel});

  final AllItemsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return SelectionPage(
      selection: viewModel.selection,
      listenable: Listenable.merge([viewModel, viewModel.load]),
      builder: (context, actions) =>
          defaultTargetPlatform == TargetPlatform.iOS
          ? AllItemsScreenIos(viewModel: viewModel, actions: actions)
          : AllItemsScreenAndroid(viewModel: viewModel, actions: actions),
    );
  }
}
