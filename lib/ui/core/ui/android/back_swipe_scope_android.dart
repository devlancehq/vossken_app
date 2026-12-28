import 'package:material_ui/material_ui.dart';

/// Tells the pages inside of a tab whether they may react to a back swipe.
///
/// The system reports a swipe to all open pages. A page only knows about the
/// pages of its own navigator, so it would also close when another page covers
/// the whole tab.
class BackSwipeScopeAndroid extends InheritedWidget {
  const BackSwipeScopeAndroid({
    super.key,
    required this.enabled,
    required super.child,
  });

  final bool enabled;

  static bool isEnabledOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<BackSwipeScopeAndroid>()
          ?.enabled ??
      true;

  @override
  bool updateShouldNotify(BackSwipeScopeAndroid oldWidget) =>
      enabled != oldWidget.enabled;
}

/// The page transition of Android, with [BackSwipeScopeAndroid].
class PageTransitionsBuilderAndroid
    extends PredictiveBackPageTransitionsBuilder {
  const PageTransitionsBuilderAndroid();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (BackSwipeScopeAndroid.isEnabledOf(context)) {
      return super.buildTransitions(
        route,
        context,
        animation,
        secondaryAnimation,
        child,
      );
    }
    return const FadeForwardsPageTransitionsBuilder().buildTransitions(
      route,
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}
