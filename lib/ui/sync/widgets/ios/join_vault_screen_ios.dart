import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/ui/ios/action_button_ios.dart';
import '../../../core/ui/ios/error_dialog_ios.dart';
import '../../../core/ui/ios/page_note_ios.dart';
import '../../../core/ui/ios/secret_key_field_ios.dart';
import '../../../core/ui/ios/step_page_ios.dart';
import '../../../core/ui/ios/text_field_ios.dart';
import '../../view_models/join_vault_viewmodel.dart';
import '../../view_models/sync_setup_viewmodel.dart';
import '../sync_setup_form.dart';
import 'sync_steps_ios.dart';

class JoinVaultScreenIos extends StatelessWidget {
  const JoinVaultScreenIos({super.key, required this.viewModel});

  final JoinVaultViewModel viewModel;

  @override
  Widget build(BuildContext context) => SyncSetupForm(
    viewModel: viewModel,
    onDone: (context) =>
        context.go(Routes.vaultJoined, extra: viewModel.deviceName),
    onError: showErrorIos,
    builder: (context, form) => switch (viewModel.step) {
      SyncSetupStep.server => SyncServerStepIos(form),
      SyncSetupStep.checked => SyncCheckedStepIos(form),
      SyncSetupStep.confirm => _Keys(form, viewModel),
    },
  );
}

class _Keys extends StatelessWidget {
  const _Keys(this.form, this.viewModel);

  final SyncSetupFormState form;
  final JoinVaultViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return StepPageIos(
      title: l10n.openVaultJoinTitle,
      bottom: ActionButtonIos(
        label: l10n.joinVaultAction,
        busy: viewModel.finish.running,
        onPressed: form.finish,
      ),
      children: [
        SyncLeadIos(l10n.joinVaultLead),
        if (form.finishError case final error?) SyncErrorIos(error),
        CupertinoListSection.insetGrouped(
          margin: EdgeInsets.zero,
          topMargin: 0,
          children: [SyncServerTileIos(viewModel)],
        ),
        SyncFieldIos(
          key: const ValueKey('vaultId'),
          label: l10n.syncVaultId,
          help: l10n.joinVaultIdHelp,
          error: form.vaultIdError,
          child: TextFieldIos(
            label: l10n.syncVaultId,
            icon: CupertinoIcons.number,
            controller: form.vaultId,
            scrollPadding: syncFieldScrollPadding,
            focusNode: form.vaultIdFocus,
            isProse: false,
            textInputAction: TextInputAction.next,
            onChanged: viewModel.setVaultId,
            onEditingComplete: form.passwordFocus.requestFocus,
          ),
        ),
        SyncPasswordFieldIos(
          form,
          onNext: form.secretKeyFocus.requestFocus,
        ),
        SyncFieldIos(
          key: const ValueKey('secretKey'),
          label: l10n.emergencyKitSecretKey,
          error: form.secretKeyError,
          child: SecretKeyFieldIos(
            label: l10n.emergencyKitSecretKey,
            icon: CupertinoIcons.lock_shield,
            controller: form.secretKey,
            focusNode: form.secretKeyFocus,
            onChanged: viewModel.setSecretKey,
            onEditingComplete: form.deviceNameFocus.requestFocus,
            textInputAction: TextInputAction.next,
          ),
        ),
        SyncDeviceNameFieldIos(form),
        if (viewModel.finish.running)
          PageNoteIos(icon: CupertinoIcons.info, l10n.joinVaultRunning),
      ],
    );
  }
}
