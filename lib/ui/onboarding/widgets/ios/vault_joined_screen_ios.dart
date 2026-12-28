import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/ui/ios/icon_list_tile_ios.dart';
import '../../../settings/view_models/settings_viewmodel.dart';
import '../vault_joined_screen.dart';
import 'vault_ready_page_ios.dart';

class VaultJoinedScreenIos extends StatelessWidget {
  const VaultJoinedScreenIos({
    super.key,
    required this.deviceName,
    required this.damaged,
    required this.viewModel,
  });

  final String deviceName;

  /// How many records couldn't be opened.
  final int damaged;
  final SettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return VaultReadyPageIos(
      viewModel: viewModel,
      title: l10n.vaultJoinedTitle,
      steps: joinedSteps(l10n, damaged, saved: l10n.vaultRestoredSaved),
      warning: damaged == 0 ? null : l10n.syncQuarantinedWarning(damaged),
      nextChildren: [
        IconListTileIos(
          icon: CupertinoIcons.arrow_2_circlepath,
          title: l10n.syncOnTitle,
          subtitle: l10n.vaultJoinedSyncText,
        ),
        if (deviceName.isNotEmpty)
          IconListTileIos(
            icon: CupertinoIcons.device_phone_portrait,
            title: l10n.vaultJoinedDevice(deviceName),
            subtitle: l10n.vaultJoinedDeviceText,
          ),
      ],
    );
  }
}
