import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show CircularProgressIndicator;
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/sync/sync_device.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/ui/desktop/grouped_list_desktop.dart';
import '../../../core/ui/desktop/labeled_field_desktop.dart';
import '../../../core/ui/desktop/password_field_desktop.dart';
import '../../../core/ui/desktop/warning_alert_desktop.dart';
import '../../view_models/sync_setup_viewmodel.dart';
import '../sync_setup_form.dart';

/// Draws a step with the space around it.
typedef SyncPageDesktop = Widget Function({
  required VoidCallback onBack,
  String? backLabel,
  required String title,
  required String text,
  required List<Widget> children,
  required Widget action,
});

/// Asks for the server that this device connects with.
class SyncServerStepDesktop extends StatelessWidget {
  const SyncServerStepDesktop(
    this.form, {
    super.key,
    required this.onBack,
    this.backLabel,
    required this.page,
  });

  final SyncSetupFormState form;
  final VoidCallback onBack;
  final String? backLabel;
  final SyncPageDesktop page;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = form.viewModel;
    return page(
      onBack: onBack,
      backLabel: backLabel,
      title: form.serverTitle,
      text: form.serverLead,
      children: [
        GroupedListDesktop(
          children: [
            GroupedRowDesktop(
              icon: LucideIcons.link,
              title: l10n.syncSetupLinkDesktop,
              details: l10n.syncSetupLinkText,
              trailing: ShadButton.outline(
                leading: const Icon(LucideIcons.clipboardPaste, size: 16),
                onPressed: form.pasteLink,
                child: Text(l10n.syncSetupPasteLink),
              ),
            ),
          ],
        ),
        if (form.linkError case final error?) SyncErrorDesktop(error),
        SyncFieldDesktop(
          key: const ValueKey('address'),
          label: l10n.syncSetupAddress,
          controller: form.address,
          focusNode: form.addressFocus,
          autofocus: viewModel.address.isEmpty,
          onChanged: viewModel.setAddress,
          onSubmitted: form.pinFocus.requestFocus,
          help: l10n.syncSetupAddressHelp,
          error: form.addressError,
        ),
        SyncFieldDesktop(
          key: const ValueKey('pin'),
          label: l10n.syncSetupPin,
          controller: form.pin,
          focusNode: form.pinFocus,
          onChanged: viewModel.setPin,
          onSubmitted: viewModel.takesInvite
              ? form.inviteFocus.requestFocus
              : () => form.check?.call(),
          help: l10n.syncSetupPinHelp,
          error: form.pinError,
        ),
        if (viewModel.takesInvite)
          SyncFieldDesktop(
            key: const ValueKey('invite'),
            label: l10n.syncSetupInvite,
            controller: form.invite,
            focusNode: form.inviteFocus,
            onChanged: viewModel.setInvite,
            onSubmitted: () => form.check?.call(),
            help: l10n.syncSetupInviteHelp,
            error: form.inviteError,
          ),
        WarningAlertDesktop(l10n.syncSetupWarning),
      ],
      action: SyncActionDesktop(
        label: l10n.syncSetupCheckAction,
        isBusy: viewModel.check.running,
        onPressed: form.check,
      ),
    );
  }
}

/// Says that the server is the right one.
class SyncCheckedStepDesktop extends StatelessWidget {
  const SyncCheckedStepDesktop(this.form, {super.key, required this.page});

  final SyncSetupFormState form;
  final SyncPageDesktop page;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = form.viewModel;
    return page(
      onBack: viewModel.back,
      backLabel: form.serverTitle,
      title: l10n.syncSetupChecked,
      text: l10n.syncSetupCheckedLead(viewModel.server!.host),
      children: [
        GroupedListDesktop(
          children: [
            for (final text in [
              l10n.syncSetupCheckedHttps,
              l10n.syncSetupCheckedPin,
              l10n.syncSetupCheckedVersion,
            ])
              GroupedRowDesktop(icon: LucideIcons.circleCheck, title: text),
          ],
        ),
        ShadAlert(
          icon: const Icon(LucideIcons.lock),
          description: Text(l10n.syncSetupCheckedNote),
        ),
      ],
      action: SyncActionDesktop(
        label: l10n.syncSetupUseAction,
        onPressed: viewModel.showConfirm,
      ),
    );
  }
}

/// The checked server, with a way back to its details.
class SyncServerRowDesktop extends StatelessWidget {
  const SyncServerRowDesktop(this.viewModel, {super.key});

  final SyncSetupViewModel viewModel;

  @override
  Widget build(BuildContext context) => GroupedRowDesktop(
    icon: LucideIcons.server,
    title: viewModel.server!.host,
    details: context.l10n.syncServerPinned,
    trailing: ShadButton.outline(
      onPressed: viewModel.back,
      child: Text(context.l10n.backupImportChange),
    ),
  );
}

class SyncPasswordFieldDesktop extends StatelessWidget {
  const SyncPasswordFieldDesktop(
    this.form, {
    super.key,
    this.autofocus = true,
    this.help,
    required this.onNext,
  });

  final SyncSetupFormState form;
  final bool autofocus;
  final String? help;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) => PasswordFieldDesktop(
    key: const ValueKey('password'),
    label: context.l10n.createVaultPasswordLabel,
    controller: form.password,
    focusNode: form.passwordFocus,
    autofocus: autofocus,
    obscured: form.viewModel.obscurePassword,
    textInputAction: TextInputAction.next,
    onChanged: form.viewModel.setPassword,
    // The default would focus the button that shows the password first.
    onEditingComplete: onNext,
    onToggleObscured: form.viewModel.toggleObscurePassword,
    help: help,
    error: form.passwordError,
  );
}

/// The last field. Its keyboard also finishes the page.
class SyncDeviceNameFieldDesktop extends StatelessWidget {
  const SyncDeviceNameFieldDesktop(this.form, {super.key});

  final SyncSetupFormState form;

  @override
  Widget build(BuildContext context) => SyncFieldDesktop(
    key: const ValueKey('deviceName'),
    label: context.l10n.syncSetupNameDesktop,
    controller: form.deviceName,
    focusNode: form.deviceNameFocus,
    inputFormatters: [LengthLimitingTextInputFormatter(maxDeviceNameLength)],
    onChanged: form.viewModel.setDeviceName,
    onSubmitted: () => form.finish?.call(),
    help: context.l10n.syncSetupNameHelp,
    error: null,
  );
}

/// A field with help below that makes room for an error.
class SyncFieldDesktop extends StatelessWidget {
  const SyncFieldDesktop({
    super.key,
    required this.label,
    required this.controller,
    required this.focusNode,
    this.autofocus = false,
    this.inputFormatters,
    required this.onChanged,
    required this.onSubmitted,
    this.help,
    required this.error,
  });

  final String label;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool autofocus;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;
  final String? help;
  final String? error;

  @override
  Widget build(BuildContext context) => LabeledFieldDesktop(
    label: label,
    help: help,
    error: error,
    child: MergeSemantics(
      child: Semantics(
        label: label,
        child: ShadInput(
          controller: controller,
          focusNode: focusNode,
          autofocus: autofocus,
          inputFormatters: inputFormatters,
          enableSuggestions: false,
          autocorrect: false,
          onChanged: onChanged,
          onEditingComplete: onSubmitted,
          decoration: ShadDecoration(hasError: error != null),
        ),
      ),
    ),
  );
}

/// An error that is not about a single field.
class SyncErrorDesktop extends StatelessWidget {
  const SyncErrorDesktop(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: ShadAlert.destructive(
      icon: const Icon(LucideIcons.circleAlert),
      description: Text(text),
    ),
  );
}

/// Leads to the next step.
class SyncActionDesktop extends StatelessWidget {
  const SyncActionDesktop({
    super.key,
    required this.label,
    this.isBusy = false,
    required this.onPressed,
  });

  final String label;
  final bool isBusy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => ShadButton(
    enabled: onPressed != null,
    onPressed: onPressed,
    leading: isBusy
        ? SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: ShadTheme.of(context).colorScheme.primaryForeground,
            ),
          )
        : null,
    child: Flexible(
      child: Text(label, overflow: TextOverflow.ellipsis),
    ),
  );
}
