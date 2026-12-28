import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show CircularProgressIndicator;
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/sync/sync_device.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/error_text.dart';
import '../../../core/ui/desktop/error_toast_desktop.dart';
import '../../../core/ui/desktop/grouped_list_desktop.dart';
import '../../../core/ui/desktop/task_page_desktop.dart';
import '../../../settings/widgets/desktop/password_change_dialog_desktop.dart';
import '../../view_models/devices_viewmodel.dart';
import '../devices_text.dart';
import '../devices_view.dart';
import 'device_dialogs_desktop.dart';
import 'sync_steps_desktop.dart';

/// Takes the place of the settings next to the sidebar.
class DevicesScreenDesktop extends StatelessWidget {
  const DevicesScreenDesktop({super.key, required this.viewModel});

  final DevicesViewModel viewModel;

  @override
  Widget build(BuildContext context) => DevicesView(
    viewModel: viewModel,
    confirmSignOut: showDeviceSignOutDialogDesktop,
    askName: showDeviceNameDialogDesktop,
    changePassword: showPasswordChangeDialogDesktop,
    onError: showErrorDesktop,
    onMessage: showMessageDesktop,
    builder: (context, view) {
      final l10n = context.l10n;
      return TaskPageDesktop(
        onBack: () => context.go(Routes.sync),
        backLabel: l10n.syncTitle,
        title: l10n.devicesTitle,
        text: l10n.devicesLead,
        children: switch ((viewModel.devices, viewModel.problem)) {
          (final devices?, _) => _devices(l10n, view, devices),
          (null, final problem?) => [
            SyncErrorDesktop(errorText(l10n, problem)),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ShadButton.outline(
                onPressed: view.retry,
                child: Text(l10n.retryAction),
              ),
            ),
          ],
          (null, null) => const [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ],
        },
      );
    },
  );

  List<Widget> _devices(
    AppLocalizations l10n,
    DevicesViewState view,
    List<SyncDevice> devices,
  ) => [
    GroupedListDesktop(
      title: l10n.devicesCount(viewModel.activeCount),
      children: [
        for (final device in devices)
          GroupedRowDesktop(
            key: ValueKey(device.deviceId),
            icon: switch (device.look) {
              DeviceLook.phone => LucideIcons.smartphone,
              DeviceLook.computer => LucideIcons.laptop,
              DeviceLook.unknown => LucideIcons.monitorSmartphone,
            },
            title: device.thisDevice
                ? l10n.deviceThisDesktop(device.shownName(l10n))
                : device.shownName(l10n),
            details: device.details(l10n),
            trailing: switch (view.action(device)) {
              _ when viewModel.signingOutId == device.deviceId =>
                const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              final action? => ShadButton.outline(
                enabled: action.onPressed != null,
                onPressed: action.onPressed,
                child: Text(action.text, semanticsLabel: action.label),
              ),
              null => ShadButton.outline(
                onPressed: view.rename,
                child: Text(
                  l10n.folderRenameAction,
                  semanticsLabel: l10n.deviceRenameDesktop,
                ),
              ),
            },
          ),
      ],
    ),
    ShadAlert(
      icon: const Icon(LucideIcons.info),
      description: Text(l10n.devicesLostText),
    ),
    Align(
      alignment: AlignmentDirectional.centerStart,
      child: ShadButton.outline(
        onPressed: view.changePassword,
        child: Flexible(
          child: Text(
            l10n.passwordChangeTitle,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    ),
  ];
}
