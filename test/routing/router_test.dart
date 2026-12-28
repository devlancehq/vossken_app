import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/routing/router.dart';
import 'package:vossken_app/routing/routes.dart';

void main() {
  const all = [
    Routes.start,
    Routes.welcome,
    Routes.createVault,
    Routes.restoreVault,
    Routes.vaultRestored,
    Routes.emergencyKit,
    Routes.unlock,
    Routes.vault,
    Routes.generator,
    Routes.settings,
    Routes.sync,
    Routes.setUpSync,
    Routes.newItem,
    '/item/a/edit',
  ];

  /// Where each route ends up in [state].
  Map<String, String> targets(VaultState state) => {
    for (final route in all) route: redirectFor(state, route) ?? route,
  };

  test('waits on the start screen until the vault was looked for', () {
    expect(targets(VaultState.unknown).values, everyElement(Routes.start));
  });

  test('leads to Welcome without a vault', () {
    expect(targets(VaultState.none), {
      for (final route in all) route: Routes.welcome,
      Routes.createVault: Routes.createVault,
      Routes.restoreVault: Routes.restoreVault,
    });
  });

  test('leads to Unlock with a locked vault', () {
    expect(targets(VaultState.locked), {
      for (final route in all) route: Routes.unlock,
      Routes.createVault: Routes.createVault,
      Routes.restoreVault: Routes.restoreVault,
    });
  });

  test('skips the start and Welcome with an open vault', () {
    expect(targets(VaultState.unlocked), {
      for (final route in all) route: route,
      Routes.start: Routes.vault,
      Routes.welcome: Routes.vault,
    });
  });
}
