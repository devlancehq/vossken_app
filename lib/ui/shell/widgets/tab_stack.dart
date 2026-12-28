import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show ScaffoldMessenger;

import '../../core/ui/android/back_swipe_scope_android.dart';

/// Keeps every tab alive and shows the one at [index]. Each tab has its own
/// messages, so one never shows up in two tabs at once.
class TabStack extends StatelessWidget {
  const TabStack({super.key, required this.index, required this.children});

  final int index;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final isCurrent = ModalRoute.isCurrentOf(context) ?? true;
    return IndexedStack(
      index: index,
      children: [
        for (final (i, child) in children.indexed)
          Offstage(
            offstage: i != index,
            child: TickerMode(
              enabled: i == index,
              child: BackSwipeScopeAndroid(
                enabled: i == index && isCurrent,
                child: ScaffoldMessenger(child: child),
              ),
            ),
          ),
      ],
    );
  }
}
