import 'package:flutter/widgets.dart';

/// Lets a page say that something of its own covers the tab bar, so that
/// VoiceOver skips the tabs.
class TabBarCoverIos extends InheritedWidget {
  const TabBarCoverIos({
    super.key,
    required this.isCovered,
    required super.child,
  });

  final ValueNotifier<bool> isCovered;

  /// Null outside of the pages with a tab bar.
  static ValueNotifier<bool>? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<TabBarCoverIos>()?.isCovered;

  @override
  bool updateShouldNotify(TabBarCoverIos oldWidget) =>
      isCovered != oldWidget.isCovered;
}
