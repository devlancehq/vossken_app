import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/ui/desktop/grouped_list_desktop.dart';
import '../../../settings/view_models/settings_viewmodel.dart';
import '../vault_joined_screen.dart';
import 'vault_ready_page_desktop.dart';

class VaultJoinedScreenDesktop extends StatelessWidget {
  const VaultJoinedScreenDesktop({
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
    return VaultReadyPageDesktop(
      viewModel: viewModel,
      title: l10n.vaultJoinedTitle,
      steps: joinedSteps(l10n, damaged, saved: l10n.vaultRestoredSavedDesktop),
      warning: damaged == 0 ? null : l10n.syncQuarantinedWarning(damaged),
      nextChildren: [
        GroupedRowDesktop(
          icon: LucideIcons.refreshCw,
          title: l10n.syncOnTitle,
          details: l10n.vaultJoinedSyncTextDesktop,
        ),
        if (deviceName.isNotEmpty)
          GroupedRowDesktop(
            icon: LucideIcons.laptop,
            title: l10n.vaultJoinedDevice(deviceName),
            details: l10n.vaultJoinedDeviceText,
          ),
      ],
    );
  }
}
