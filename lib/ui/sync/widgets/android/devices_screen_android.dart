import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/sync/sync_device.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/ui/android/error_snack_bar_android.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../../core/ui/android/titled_list_android.dart';
import '../../../core/ui/retry_view.dart';
import '../../view_models/devices_viewmodel.dart';
import '../devices_text.dart';
import '../devices_view.dart';
import 'device_dialogs_android.dart';
import 'sync_steps_android.dart';

class DevicesScreenAndroid extends StatelessWidget {
  const DevicesScreenAndroid({super.key, required this.viewModel});

  final DevicesViewModel viewModel;

  @override
  Widget build(BuildContext context) => DevicesView(
    viewModel: viewModel,
    confirmSignOut: showDeviceSignOutDialogAndroid,
    askName: showDeviceNameDialogAndroid,
    changePassword: (context) => context.push<bool>(Routes.changePassword),
    onError: showErrorAndroid,
    onMessage: showMessageAndroid,
    builder: (context, view) => Scaffold(
      appBar: AppBar(title: Text(context.l10n.devicesTitle)),
      body: switch ((viewModel.devices, viewModel.problem)) {
        (final devices?, _) => _Devices(view, devices),
        (null, final problem?) => RetryView(
          error: problem,
          onRetry: view.retry,
        ),
        (null, null) => const Center(child: CircularProgressIndicator()),
      },
    ),
  );
}

class _Devices extends StatelessWidget {
  const _Devices(this.view, this.devices);

  final DevicesViewState view;
  final List<SyncDevice> devices;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = view.viewModel;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        SyncLeadAndroid(l10n.devicesLead),
        TitledListAndroid(
          title: l10n.devicesCount(viewModel.activeCount),
          children: [
            for (final device in devices)
              ListTile(
                key: ValueKey(device.deviceId),
                leading: GroupedListIcon(switch (device.look) {
                  DeviceLook.phone => Icons.smartphone,
                  DeviceLook.computer => Icons.laptop,
                  DeviceLook.unknown => Icons.devices_other,
                }),
                title: Text(
                  device.thisDevice
                      ? l10n.deviceThis(device.shownName(l10n))
                      : device.shownName(l10n),
                ),
                subtitle: Text(device.details(l10n)),
                trailing: switch (view.action(device)) {
                  _ when viewModel.signingOutId == device.deviceId =>
                    const Padding(
                      padding: EdgeInsetsDirectional.only(end: 16),
                      child: SizedBox.square(
                        dimension: 24,
                        child: CircularProgressIndicator(strokeWidth: 3),
                      ),
                    ),
                  final action? => TextButton(
                    onPressed: action.onPressed,
                    child: Text(action.text, semanticsLabel: action.label),
                  ),
                  null => null,
                },
                contentPadding: const EdgeInsetsDirectional.only(
                  start: 16,
                  end: 8,
                ),
              ),
          ],
        ),
        if (viewModel.thisDevice case final thisDevice?) ...[
          const SizedBox(height: 16),
          GroupedList(
            children: [
              ListTile(
                leading: const GroupedListIcon(Icons.edit_outlined),
                title: Text(l10n.deviceRename),
                subtitle: Text(thisDevice.shownName(l10n)),
                trailing: const Icon(Icons.chevron_right),
                onTap: view.rename,
              ),
            ],
          ),
        ],
        TitledListAndroid(
          title: l10n.devicesLost,
          children: [
            ListTile(
              leading: const GroupedListIcon(Icons.lock_reset),
              title: Text(l10n.passwordChangeTitle),
              subtitle: Text(l10n.devicesLostText),
              trailing: const Icon(Icons.chevron_right),
              onTap: view.changePassword,
            ),
          ],
        ),
      ],
    );
  }
}
