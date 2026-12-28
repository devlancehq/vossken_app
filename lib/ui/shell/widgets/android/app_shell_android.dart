import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../app_section.dart';

class AppShellAndroid extends StatelessWidget {
  const AppShellAndroid({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final section = navigationShell.section;
    // The back button leads to the vault before it leaves the app.
    return PopScope(
      canPop: section == AppSection.vault,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) navigationShell.open(AppSection.vault);
      },
      child: Scaffold(
        body: navigationShell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: section.index,
          onDestinationSelected: (index) =>
              navigationShell.open(AppSection.values[index]),
          destinations: [
            for (final section in AppSection.values)
              switch (section) {
                AppSection.vault => NavigationDestination(
                  icon: const Icon(Icons.lock_outlined),
                  selectedIcon: const Icon(Icons.lock),
                  label: l10n.vaultTitle,
                ),
                AppSection.generator => NavigationDestination(
                  icon: const Icon(Icons.password),
                  label: l10n.generatorTitle,
                ),
                AppSection.settings => NavigationDestination(
                  icon: const Icon(Icons.settings_outlined),
                  selectedIcon: const Icon(Icons.settings),
                  label: l10n.settingsTitle,
                ),
              },
          ],
        ),
      ),
    );
  }
}
