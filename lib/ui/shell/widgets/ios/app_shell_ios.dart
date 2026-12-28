import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/ui/ios/tab_bar_cover_ios.dart';
import '../app_section.dart';

/// Works like [CupertinoTabScaffold], but the router keeps the tabs.
class AppShellIos extends StatefulWidget {
  const AppShellIos({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<AppShellIos> createState() => _AppShellIosState();
}

class _AppShellIosState extends State<AppShellIos> {
  // Not disposed: a page can still change it while the shell goes away.
  final _isTabBarCovered = ValueNotifier(false);

  @override
  Widget build(BuildContext context) {
    final AppShellIos(:navigationShell) = widget;
    final l10n = context.l10n;
    final media = MediaQuery.of(context);
    final tabBar = CupertinoTabBar(
      currentIndex: navigationShell.section.index,
      onTap: (index) => navigationShell.open(AppSection.values[index]),
      items: [
        for (final section in AppSection.values)
          switch (section) {
            AppSection.vault => BottomNavigationBarItem(
              icon: const Icon(CupertinoIcons.lock),
              label: l10n.vaultTitle,
            ),
            AppSection.generator => BottomNavigationBarItem(
              icon: const Icon(CupertinoIcons.pencil_ellipsis_rectangle),
              label: l10n.generatorTitle,
            ),
            AppSection.settings => BottomNavigationBarItem(
              icon: const Icon(CupertinoIcons.gear_alt),
              label: l10n.settingsTitle,
            ),
          },
      ],
    );

    return Stack(
      children: [
        // The content scrolls behind the bar, which is see-through.
        MediaQuery(
          data: media.copyWith(
            padding: media.padding.copyWith(
              bottom: media.viewPadding.bottom + tabBar.preferredSize.height,
            ),
          ),
          child: TabBarCoverIos(
            isCovered: _isTabBarCovered,
            child: navigationShell,
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          // As in iOS, the labels keep their size.
          child: MediaQuery.withNoTextScaling(
            child: ValueListenableBuilder(
              valueListenable: _isTabBarCovered,
              builder: (context, isCovered, tabBar) =>
                  ExcludeSemantics(excluding: isCovered, child: tabBar),
              child: tabBar,
            ),
          ),
        ),
      ],
    );
  }
}
