import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/ui/android/bottom_button_android.dart';
import '../../../core/ui/android/error_snack_bar_android.dart';
import '../../../core/ui/android/field_error_android.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../../core/ui/android/page_note_android.dart';
import '../../../core/ui/android/secret_key_field_android.dart';
import '../../../core/ui/android/step_page_android.dart';
import '../../view_models/join_vault_viewmodel.dart';
import '../../view_models/sync_setup_viewmodel.dart';
import '../sync_setup_form.dart';
import 'sync_steps_android.dart';

class JoinVaultScreenAndroid extends StatelessWidget {
  const JoinVaultScreenAndroid({super.key, required this.viewModel});

  final JoinVaultViewModel viewModel;

  @override
  Widget build(BuildContext context) => SyncSetupForm(
    viewModel: viewModel,
    onDone: (context) =>
        context.go(Routes.vaultJoined, extra: viewModel.deviceName),
    onError: showErrorAndroid,
    builder: (context, form) => switch (viewModel.step) {
      SyncSetupStep.server => SyncServerStepAndroid(form),
      SyncSetupStep.checked => SyncCheckedStepAndroid(form),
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
    return StepPageAndroid(
      title: l10n.openVaultJoinTitle,
      bottom: BottomButtonAndroid(
        label: l10n.joinVaultAction,
        isBusy: viewModel.finish.running,
        onPressed: form.finish,
      ),
      children: [
        SyncLeadAndroid(l10n.joinVaultLead),
        if (form.finishError case final error?)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: FieldErrorAndroid(error),
          ),
        GroupedList(children: [SyncServerTileAndroid(viewModel)]),
        TextField(
          key: const ValueKey('vaultId'),
          controller: form.vaultId,
          focusNode: form.vaultIdFocus,
          scrollPadding: syncFieldScrollPadding,
          enableSuggestions: false,
          autocorrect: false,
          textInputAction: TextInputAction.next,
          onChanged: viewModel.setVaultId,
          decoration: syncDecorationAndroid(
            label: l10n.syncVaultId,
            icon: Icons.tag,
            help: l10n.joinVaultIdHelp,
            error: form.vaultIdError,
          ),
        ),
        SyncPasswordFieldAndroid(
          form,
          onNext: form.secretKeyFocus.requestFocus,
        ),
        SecretKeyFieldAndroid(
          key: const ValueKey('secretKey'),
          label: l10n.emergencyKitSecretKey,
          controller: form.secretKey,
          focusNode: form.secretKeyFocus,
          onChanged: viewModel.setSecretKey,
          onEditingComplete: form.deviceNameFocus.requestFocus,
          textInputAction: TextInputAction.next,
          error: form.secretKeyError,
        ),
        SyncDeviceNameFieldAndroid(form),
        if (viewModel.finish.running)
          PageNoteAndroid(icon: Icons.info_outline, l10n.joinVaultRunning),
      ],
    );
  }
}
