import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/ui/desktop/error_toast_desktop.dart';
import '../../../core/ui/desktop/grouped_list_desktop.dart';
import '../../../core/ui/desktop/task_page_desktop.dart';
import '../../../core/ui/desktop/warning_alert_desktop.dart';
import '../../view_models/server_pin_viewmodel.dart';
import '../server_pin_form.dart';
import 'sync_steps_desktop.dart';

/// Takes the place of the settings next to the sidebar.
class ServerPinScreenDesktop extends StatelessWidget {
  const ServerPinScreenDesktop({super.key, required this.viewModel});

  final ServerPinViewModel viewModel;

  @override
  Widget build(BuildContext context) => ServerPinForm(
    viewModel: viewModel,
    onDone: (context) => context.go(Routes.sync),
    onError: showErrorDesktop,
    builder: (context, form) {
      final l10n = context.l10n;
      return TaskPageDesktop(
        onBack: () => context.go(Routes.sync),
        backLabel: l10n.syncTitle,
        title: l10n.serverPinTitle,
        text: l10n.serverPinLead,
        children: [
          GroupedListDesktop(
            children: [
              GroupedRowDesktop(
                icon: LucideIcons.keyRound,
                title: l10n.serverPinCurrent,
                details: viewModel.currentPin,
              ),
            ],
          ),
          SyncFieldDesktop(
            key: const ValueKey('pin'),
            label: l10n.serverPinTitle,
            controller: form.pin,
            focusNode: form.focus,
            autofocus: true,
            onChanged: viewModel.setPin,
            onSubmitted: () => form.submit?.call(),
            help: l10n.serverPinHelp,
            error: form.error,
          ),
          WarningAlertDesktop(l10n.serverPinNote),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: SyncActionDesktop(
              label: l10n.serverPinSaveAction,
              isBusy: form.isBusy,
              onPressed: form.submit,
            ),
          ),
        ],
      );
    },
  );
}
