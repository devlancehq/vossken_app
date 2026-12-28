import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/ui/desktop/error_toast_desktop.dart';
import '../../../core/ui/desktop/grouped_list_desktop.dart';
import '../../../core/ui/desktop/task_page_desktop.dart';
import '../../view_models/sync_setup_viewmodel.dart';
import '../sync_setup_form.dart';
import 'sync_server_sees_dialog_desktop.dart';
import 'sync_steps_desktop.dart';

/// Takes the place of the settings next to the sidebar.
class SyncSetupScreenDesktop extends StatelessWidget {
  const SyncSetupScreenDesktop({super.key, required this.viewModel});

  final SyncSetupViewModel viewModel;

  @override
  Widget build(BuildContext context) => SyncSetupForm(
    viewModel: viewModel,
    onDone: (context) => context.go(Routes.sync),
    onError: showErrorDesktop,
    builder: (context, form) => ExcludeFocus(
      excluding: form.viewModel.isBusy,
      child: switch (form.viewModel.step) {
        SyncSetupStep.server => SyncServerStepDesktop(
          form,
          onBack: () => context.go(Routes.sync),
          backLabel: context.l10n.syncTitle,
          page: _page,
        ),
        SyncSetupStep.checked => SyncCheckedStepDesktop(form, page: _page),
        SyncSetupStep.confirm => _Confirm(form),
      },
    ),
  );
}

Widget _page({
  required VoidCallback onBack,
  String? backLabel,
  required String title,
  required String text,
  required List<Widget> children,
  required Widget action,
}) => TaskPageDesktop(
  onBack: onBack,
  backLabel: backLabel,
  title: title,
  text: text,
  children: [
    ...children,
    Align(alignment: AlignmentDirectional.centerStart, child: action),
  ],
);

class _Confirm extends StatelessWidget {
  const _Confirm(this.form);

  final SyncSetupFormState form;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = form.viewModel;
    return TaskPageDesktop(
      onBack: viewModel.back,
      backLabel: l10n.syncSetupServerTitle,
      title: l10n.syncSetupTitle,
      text: l10n.syncSetupLeadDesktop,
      children: [
        if (form.finishError case final error?) SyncErrorDesktop(error),
        GroupedListDesktop(
          children: [
            SyncServerRowDesktop(viewModel),
            GroupedRowDesktop(
              icon: LucideIcons.eye,
              title: l10n.syncSetupSees,
              details: l10n.syncSetupSeesText,
              trailing: const Icon(LucideIcons.chevronRight, size: 16),
              onPressed: () =>
                  unawaited(showSyncServerSeesDialogDesktop(context)),
            ),
          ],
        ),
        SyncPasswordFieldDesktop(
          form,
          help: l10n.syncSetupPasswordHelp,
          onNext: form.deviceNameFocus.requestFocus,
        ),
        SyncDeviceNameFieldDesktop(form),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: SyncActionDesktop(
            label: l10n.syncSetupAction,
            isBusy: viewModel.finish.running,
            onPressed: form.finish,
          ),
        ),
      ],
    );
  }
}
