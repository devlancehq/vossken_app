import 'package:go_router/go_router.dart';

/// The parts of the app that the main navigation switches between, in the
/// order of the router's branches.
enum AppSection { vault, generator, settings }

extension AppSectionNavigation on StatefulNavigationShell {
  AppSection get section => AppSection.values[currentIndex];

  /// Opening the current section again leads back to its first screen.
  void open(AppSection section) => goBranch(
    section.index,
    initialLocation: section.index == currentIndex,
  );
}
