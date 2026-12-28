import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../domain/models/sync/sync_device.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/ui/ios/error_dialog_ios.dart';
import '../../../core/ui/ios/icon_list_tile_ios.dart';
import '../../../core/ui/ios/titled_list_ios.dart';
import '../../../core/ui/retry_view.dart';
import '../../view_models/devices_viewmodel.dart';
import '../devices_text.dart';
import '../devices_view.dart';
import 'device_dialogs_ios.dart';
import 'sync_steps_ios.dart';

class DevicesScreenIos extends StatelessWidget {
  const DevicesScreenIos({super.key, required this.viewModel});

  final DevicesViewModel viewModel;

  @override
  Widget build(BuildContext context) => DevicesView(
    viewModel: viewModel,
    confirmSignOut: showDeviceSignOutDialogIos,
    askName: showDeviceNameDialogIos,
    changePassword: (context) => context.push<bool>(Routes.changePassword),
    onError: showErrorIos,
    onMessage: (_, _) => unawaited(HapticFeedback.lightImpact()),
    builder: (context, view) => CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: CupertinoNavigationBar(
        transitionBetweenRoutes: false,
        leading: CupertinoNavigationBarBackButton(
          previousPageTitle: context.l10n.backAction,
          onPressed: () => Navigator.of(context).pop(),
        ),
        middle: Text(context.l10n.devicesTitle),
      ),
      child: SafeArea(
        child: switch ((viewModel.devices, viewModel.problem)) {
          (final devices?, _) => _Devices(view, devices),
          (null, final problem?) => RetryView(
            error: problem,
            onRetry: view.retry,
          ),
          (null, null) => const Center(child: CupertinoActivityIndicator()),
        },
      ),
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
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 24,
        children: [
          SyncLeadIos(l10n.devicesLead),
          TitledListIos(
            title: l10n.devicesCount(viewModel.activeCount),
            children: [
              for (final device in devices)
                IconListTileIos(
                  key: ValueKey(device.deviceId),
                  icon: switch (device.look) {
                    DeviceLook.phone => CupertinoIcons.device_phone_portrait,
                    DeviceLook.computer => CupertinoIcons.device_laptop,
                    DeviceLook.unknown => CupertinoIcons.question_circle,
                  },
                  title: device.thisDevice
                      ? l10n.deviceThis(device.shownName(l10n))
                      : device.shownName(l10n),
                  titleLines: 2,
                  subtitle: device.details(l10n),
                  trailing: switch (view.action(device)) {
                    _ when viewModel.signingOutId == device.deviceId =>
                      const CupertinoActivityIndicator(),
                    final action? => CupertinoButton(
                      padding: const EdgeInsetsDirectional.only(start: 12),
                      minimumSize: const Size.square(44),
                      onPressed: action.onPressed,
                      // Leaves room for the name with large text.
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 110),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            action.text,
                            semanticsLabel: action.label,
                          ),
                        ),
                      ),
                    ),
                    null => null,
                  },
                ),
            ],
          ),
          if (viewModel.thisDevice case final thisDevice?)
            CupertinoListSection.insetGrouped(
              margin: EdgeInsets.zero,
              topMargin: 0,
              children: [
                IconListTileIos(
                  icon: CupertinoIcons.pencil,
                  title: l10n.deviceRename,
                  subtitle: thisDevice.shownName(l10n),
                  onTap: view.rename,
                ),
              ],
            ),
          TitledListIos(
            title: l10n.devicesLost,
            children: [
              IconListTileIos(
                icon: CupertinoIcons.lock_rotation,
                title: l10n.passwordChangeTitle,
                subtitle: l10n.devicesLostText,
                subtitleLines: 8,
                onTap: view.changePassword,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
