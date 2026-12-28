import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../../settings/view_models/settings_viewmodel.dart';
import '../vault_joined_screen.dart';
import 'vault_ready_page_android.dart';

class VaultJoinedScreenAndroid extends StatelessWidget {
  const VaultJoinedScreenAndroid({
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
    return VaultReadyPageAndroid(
      viewModel: viewModel,
      title: l10n.vaultJoinedTitle,
      steps: joinedSteps(l10n, damaged, saved: l10n.vaultRestoredSaved),
      warning: damaged == 0 ? null : l10n.syncQuarantinedWarning(damaged),
      nextChildren: [
        ListTile(
          leading: const GroupedListIcon(Icons.sync),
          title: Text(l10n.syncOnTitle),
          subtitle: Text(l10n.vaultJoinedSyncText),
        ),
        if (deviceName.isNotEmpty)
          ListTile(
            leading: const GroupedListIcon(Icons.smartphone),
            title: Text(l10n.vaultJoinedDevice(deviceName)),
            subtitle: Text(l10n.vaultJoinedDeviceText),
          ),
      ],
    );
  }
}
