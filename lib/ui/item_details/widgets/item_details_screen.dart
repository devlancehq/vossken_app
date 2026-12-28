import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../selection/widgets/selection_actions.dart';
import '../view_models/item_details_viewmodel.dart';
import 'android/item_details_screen_android.dart';
import 'ios/item_details_screen_ios.dart';

/// The details of an item as a screen of its own. On desktop they are part of
/// the vault screen instead.
class ItemDetailsScreen extends StatelessWidget {
  const ItemDetailsScreen({
    super.key,
    required this.viewModel,
    this.openedFrom,
  });

  final ItemDetailsViewModel viewModel;

  /// Title of the page before this one, if it isn't the item's folder.
  final String? openedFrom;

  @override
  Widget build(BuildContext context) => SelectionActions(
    builder: (context, actions) {
      void move() => unawaited(actions.move(viewModel.itemId));
      return switch (defaultTargetPlatform) {
        TargetPlatform.iOS => ItemDetailsScreenIos(
          viewModel: viewModel,
          onMove: move,
          openedFrom: openedFrom,
        ),
        _ => ItemDetailsScreenAndroid(viewModel: viewModel, onMove: move),
      };
    },
  );
}
