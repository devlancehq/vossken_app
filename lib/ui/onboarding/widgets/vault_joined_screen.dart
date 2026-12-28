import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../l10n/l10n.dart';
import '../../settings/view_models/settings_viewmodel.dart';
import 'android/vault_joined_screen_android.dart';
import 'desktop/vault_joined_screen_desktop.dart';
import 'ios/vault_joined_screen_ios.dart';
import 'vault_ready_step.dart';

/// Picks the Vault ready screen of a joined vault for the current platform.
class VaultJoinedScreen extends StatelessWidget {
  const VaultJoinedScreen({
    super.key,
    required this.deviceName,
    required this.viewModel,
  });

  /// May be empty.
  final String deviceName;
  final SettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel,
    builder: (context, _) {
      final name = deviceName.trim();
      final damaged = viewModel.syncQuarantined;
      return switch (defaultTargetPlatform) {
        TargetPlatform.iOS => VaultJoinedScreenIos(
          deviceName: name,
          damaged: damaged,
          viewModel: viewModel,
        ),
        TargetPlatform.macOS ||
        TargetPlatform.linux ||
        TargetPlatform.windows => VaultJoinedScreenDesktop(
          deviceName: name,
          damaged: damaged,
          viewModel: viewModel,
        ),
        _ => VaultJoinedScreenAndroid(
          deviceName: name,
          damaged: damaged,
          viewModel: viewModel,
        ),
      };
    },
  );
}

List<VaultReadyStep> joinedSteps(
  AppLocalizations l10n,
  int damaged, {
  required String saved,
}) => [
  VaultReadyStep(l10n.syncSetupCheckedPin),
  VaultReadyStep(l10n.vaultJoinedChecked, isComplete: damaged == 0),
  VaultReadyStep(saved),
];
