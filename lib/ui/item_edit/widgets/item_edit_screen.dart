import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../view_models/item_edit_viewmodel.dart';
import 'android/item_edit_screen_android.dart';
import 'ios/item_edit_screen_ios.dart';

/// The item form as a screen of its own. On desktop it is part of the vault
/// screen instead.
class ItemEditScreen extends StatelessWidget {
  const ItemEditScreen({super.key, required this.viewModel});

  final ItemEditViewModel viewModel;

  @override
  Widget build(BuildContext context) => switch (defaultTargetPlatform) {
    TargetPlatform.iOS => ItemEditScreenIos(viewModel: viewModel),
    _ => ItemEditScreenAndroid(viewModel: viewModel),
  };
}
