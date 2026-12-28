import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/ui/ios/action_button_ios.dart';
import '../../../core/ui/ios/error_dialog_ios.dart';
import '../../../core/ui/ios/icon_list_tile_ios.dart';
import '../../../core/ui/ios/modal_sheet_ios.dart';
import '../../../core/ui/ios/sheet_header_ios.dart';
import '../../../core/ui/ios/step_page_ios.dart';
import '../../view_models/sync_setup_viewmodel.dart';
import '../sync_setup_form.dart';
import '../sync_text.dart';
import 'sync_steps_ios.dart';

class SyncSetupScreenIos extends StatelessWidget {
  const SyncSetupScreenIos({super.key, required this.viewModel});

  final SyncSetupViewModel viewModel;

  @override
  Widget build(BuildContext context) => SyncSetupForm(
    viewModel: viewModel,
    onDone: (context) => context.pop(true),
    onError: showErrorIos,
    builder: (context, form) => switch (form.viewModel.step) {
      SyncSetupStep.server => SyncServerStepIos(form, isStart: true),
      SyncSetupStep.checked => SyncCheckedStepIos(form),
      SyncSetupStep.confirm => _Confirm(form),
    },
  );
}

class _Confirm extends StatelessWidget {
  const _Confirm(this.form);

  final SyncSetupFormState form;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = form.viewModel;
    return StepPageIos(
      title: l10n.syncSetupTitle,
      bottom: ActionButtonIos(
        label: l10n.syncSetupAction,
        busy: viewModel.finish.running,
        onPressed: form.finish,
      ),
      children: [
        if (form.finishError case final error?) SyncErrorIos(error),
        CupertinoListSection.insetGrouped(
          margin: EdgeInsets.zero,
          topMargin: 0,
          additionalDividerMargin: IconListTileIos.additionalDividerMargin,
          children: [
            SyncServerTileIos(viewModel),
            IconListTileIos(
              icon: CupertinoIcons.eye,
              title: l10n.syncSetupSees,
              subtitle: l10n.syncSetupSeesText,
              onTap: () => unawaited(_showServerSees(context)),
            ),
          ],
        ),
        SyncPasswordFieldIos(
          form,
          help: l10n.syncSetupPasswordHelp,
          onNext: form.deviceNameFocus.requestFocus,
        ),
        SyncDeviceNameFieldIos(form),
      ],
    );
  }
}

Future<void> _showServerSees(BuildContext context) => showModalSheetIos<void>(
  context: context,
  header: SheetHeaderIos(
    leading: const SizedBox.shrink(),
    title: context.l10n.syncSetupSees,
    trailing: Builder(
      builder: (context) => BarTextButtonIos.main(
        label: context.l10n.doneAction,
        onPressed: () => Navigator.of(context).pop(),
      ),
    ),
  ),
  builder: (context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          SyncLeadIos(l10n.syncSetupSeesLead),
          SyncRowsIos(
            title: l10n.syncSetupCanSee,
            texts: serverSees(l10n),
            icon: CupertinoIcons.eye,
          ),
          SyncRowsIos(
            title: l10n.syncSetupNeverSees,
            texts: serverNeverSees(l10n),
            icon: CupertinoIcons.eye_slash,
          ),
        ],
      ),
    );
  },
);
