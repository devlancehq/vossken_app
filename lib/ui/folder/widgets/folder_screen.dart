import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../selection/widgets/selection_page.dart';
import '../view_models/folder_viewmodel.dart';
import 'android/folder_screen_android.dart';
import 'ios/folder_screen_ios.dart';

/// A folder as a screen of its own. On desktop it is part of the vault screen
/// instead.
///
/// Closes when the folder is deleted, as soon as no other page covers it.
class FolderScreen extends StatefulWidget {
  const FolderScreen({super.key, required this.viewModel, this.openedFrom});

  final FolderViewModel viewModel;

  /// Title of the page before this one, if it isn't the folder around it.
  final String? openedFrom;

  @override
  State<FolderScreen> createState() => _FolderScreenState();
}

class _FolderScreenState extends State<FolderScreen> {
  bool _closed = false;

  void _close() {
    _closed = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isCurrent = ModalRoute.isCurrentOf(context) ?? true;
    final viewModel = widget.viewModel;
    return SelectionPage(
      selection: viewModel.selection,
      listenable: Listenable.merge([viewModel, viewModel.load]),
      builder: (context, actions) {
        if (viewModel.isGone && isCurrent && !_closed) _close();
        return defaultTargetPlatform == TargetPlatform.iOS
            ? FolderScreenIos(
                viewModel: viewModel,
                actions: actions,
                openedFrom: widget.openedFrom,
              )
            : FolderScreenAndroid(viewModel: viewModel, actions: actions);
      },
    );
  }
}
