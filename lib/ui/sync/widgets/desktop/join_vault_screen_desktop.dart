import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/ui/desktop/back_button_desktop.dart';
import '../../../core/ui/desktop/centered_page_desktop.dart';
import '../../../core/ui/desktop/error_toast_desktop.dart';
import '../../../core/ui/desktop/grouped_list_desktop.dart';
import '../../../core/ui/desktop/secret_key_field_desktop.dart';
import '../../../onboarding/widgets/desktop/onboarding_header_desktop.dart';
import '../../view_models/join_vault_viewmodel.dart';
import '../../view_models/sync_setup_viewmodel.dart';
import '../sync_setup_form.dart';
import 'sync_steps_desktop.dart';

/// Fills the window, because there is no vault for a sidebar yet.
class JoinVaultScreenDesktop extends StatelessWidget {
  const JoinVaultScreenDesktop({super.key, required this.viewModel});

  final JoinVaultViewModel viewModel;

  @override
  Widget build(BuildContext context) => SyncSetupForm(
    viewModel: viewModel,
    onDone: (context) =>
        context.go(Routes.vaultJoined, extra: viewModel.deviceName),
    onError: showErrorDesktop,
    builder: (context, form) => ExcludeFocus(
      excluding: viewModel.isBusy,
      child: switch (viewModel.step) {
        SyncSetupStep.server => SyncServerStepDesktop(
          form,
          onBack: context.pop,
          page: _page,
        ),
        SyncSetupStep.checked => SyncCheckedStepDesktop(form, page: _page),
        SyncSetupStep.confirm => _Keys(form, viewModel),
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
}) => CenteredPageDesktop(
  children: [
    Align(
      alignment: AlignmentDirectional.centerStart,
      child: BackButtonDesktop(label: backLabel, onPressed: onBack),
    ),
    OnboardingHeaderDesktop(title: title, subtitle: text),
    ...children,
    action,
  ],
);

class _Keys extends StatelessWidget {
  const _Keys(this.form, this.viewModel);

  final SyncSetupFormState form;
  final JoinVaultViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _page(
      onBack: viewModel.back,
      backLabel: form.serverTitle,
      title: l10n.openVaultJoinTitle,
      text: l10n.joinVaultLead,
      children: [
        if (form.finishError case final error?) SyncErrorDesktop(error),
        GroupedListDesktop(children: [SyncServerRowDesktop(viewModel)]),
        SyncFieldDesktop(
          key: const ValueKey('vaultId'),
          label: l10n.syncVaultId,
          controller: form.vaultId,
          focusNode: form.vaultIdFocus,
          autofocus: true,
          onChanged: viewModel.setVaultId,
          onSubmitted: form.passwordFocus.requestFocus,
          help: l10n.joinVaultIdHelp,
          error: form.vaultIdError,
        ),
        SyncPasswordFieldDesktop(
          form,
          autofocus: false,
          onNext: form.secretKeyFocus.requestFocus,
        ),
        SecretKeyFieldDesktop(
          key: const ValueKey('secretKey'),
          label: l10n.emergencyKitSecretKey,
          controller: form.secretKey,
          focusNode: form.secretKeyFocus,
          onChanged: viewModel.setSecretKey,
          onEditingComplete: form.deviceNameFocus.requestFocus,
          textInputAction: TextInputAction.next,
          error: form.secretKeyError,
        ),
        SyncDeviceNameFieldDesktop(form),
        ShadAlert(
          icon: Icon(
            viewModel.finish.running ? LucideIcons.info : LucideIcons.lock,
          ),
          description: Text(
            viewModel.finish.running
                ? l10n.joinVaultRunning
                : l10n.joinVaultKeysNote,
          ),
        ),
      ],
      action: SyncActionDesktop(
        label: l10n.joinVaultAction,
        isBusy: viewModel.finish.running,
        onPressed: form.finish,
      ),
    );
  }
}
