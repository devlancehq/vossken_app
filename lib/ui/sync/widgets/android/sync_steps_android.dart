import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/sync/sync_device.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/themes/android_theme.dart';
import '../../../core/themes/colors.dart';
import '../../../core/ui/android/bottom_button_android.dart';
import '../../../core/ui/android/field_error_android.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../../core/ui/android/page_note_android.dart';
import '../../../core/ui/android/step_page_android.dart';
import '../../../core/ui/android/visibility_button_android.dart';
import '../../../core/ui/info_card.dart';
import '../../view_models/sync_setup_viewmodel.dart';
import '../sync_setup_form.dart';

/// Asks for the server that this device connects with.
class SyncServerStepAndroid extends StatelessWidget {
  const SyncServerStepAndroid(this.form, {super.key, this.isStart = false});

  final SyncSetupFormState form;

  /// See [StepPageAndroid.isStart].
  final bool isStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final viewModel = form.viewModel;
    return StepPageAndroid(
      title: form.serverTitle,
      isStart: isStart,
      bottom: BottomButtonAndroid(
        label: l10n.syncSetupCheckAction,
        isBusy: viewModel.check.running,
        onPressed: form.check,
      ),
      children: [
        SyncLeadAndroid(form.serverLead),
        DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                Icon(
                  Icons.qr_code_scanner,
                  color: theme.colorScheme.primary,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.syncSetupLink,
                        style: theme.textTheme.titleSmall,
                      ),
                      Text(
                        l10n.syncSetupLinkText,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton.tonal(
                            onPressed: form.scan,
                            child: Text(l10n.scanAction),
                          ),
                          TextButton(
                            onPressed: form.pasteLink,
                            child: Text(l10n.syncSetupPasteLink),
                          ),
                        ],
                      ),
                      if (form.linkError case final error?)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: FieldErrorAndroid(error),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        TextField(
          key: const ValueKey('address'),
          controller: form.address,
          scrollPadding: syncFieldScrollPadding,
          focusNode: form.addressFocus,
          keyboardType: TextInputType.url,
          enableSuggestions: false,
          autocorrect: false,
          textInputAction: TextInputAction.next,
          onChanged: viewModel.setAddress,
          decoration: syncDecorationAndroid(
            label: l10n.syncSetupAddress,
            icon: Icons.link,
            help: l10n.syncSetupAddressHelp,
            error: form.addressError,
          ),
        ),
        TextField(
          key: const ValueKey('pin'),
          controller: form.pin,
          scrollPadding: syncFieldScrollPadding,
          focusNode: form.pinFocus,
          enableSuggestions: false,
          autocorrect: false,
          textInputAction: viewModel.takesInvite
              ? TextInputAction.next
              : TextInputAction.done,
          onChanged: viewModel.setPin,
          onSubmitted: viewModel.takesInvite
              ? null
              : (_) => form.check?.call(),
          decoration: syncDecorationAndroid(
            label: l10n.syncSetupPin,
            icon: Icons.key_outlined,
            help: l10n.syncSetupPinHelp,
            error: form.pinError,
          ),
        ),
        if (viewModel.takesInvite)
          TextField(
            key: const ValueKey('invite'),
            controller: form.invite,
            scrollPadding: syncFieldScrollPadding,
            focusNode: form.inviteFocus,
            enableSuggestions: false,
            autocorrect: false,
            textInputAction: TextInputAction.done,
            onChanged: viewModel.setInvite,
            onSubmitted: (_) => form.check?.call(),
            decoration: syncDecorationAndroid(
              label: l10n.syncSetupInvite,
              icon: Icons.confirmation_number_outlined,
              help: l10n.syncSetupInviteHelp,
              error: form.inviteError,
            ),
          ),
        InfoCard(
          message: l10n.syncSetupWarning,
          tone: InfoCardTone.warning,
          style: AndroidTheme.infoCardStyle(context),
        ),
      ],
    );
  }
}

/// A field with help below that makes room for an error.
InputDecoration syncDecorationAndroid({
  required String label,
  required IconData icon,
  required String? help,
  required String? error,
  Widget? suffixIcon,
}) => InputDecoration(
  labelText: label,
  prefixIcon: Icon(icon),
  suffixIcon: suffixIcon,
  helperText: help,
  helperMaxLines: 4,
  error: error == null ? null : FieldErrorAndroid(error),
);

/// Says that the server is the right one.
class SyncCheckedStepAndroid extends StatelessWidget {
  const SyncCheckedStepAndroid(this.form, {super.key});

  final SyncSetupFormState form;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return StepPageAndroid(
      title: l10n.syncSetupChecked,
      bottom: BottomButtonAndroid(
        label: l10n.syncSetupUseAction,
        onPressed: form.viewModel.showConfirm,
      ),
      children: [
        SyncLeadAndroid(
          l10n.syncSetupCheckedLead(form.viewModel.server!.host),
        ),
        GroupedList(
          children: [
            for (final text in [
              l10n.syncSetupCheckedHttps,
              l10n.syncSetupCheckedPin,
              l10n.syncSetupCheckedVersion,
            ])
              ListTile(
                minTileHeight: 56,
                leading: Icon(
                  Icons.check_circle_outline,
                  color: context.vossken.success,
                ),
                title: Text(text),
              ),
          ],
        ),
        PageNoteAndroid(
          icon: Icons.lock_outline,
          l10n.syncSetupCheckedNote,
        ),
      ],
    );
  }
}

/// The checked server, with a way back to its details.
class SyncServerTileAndroid extends StatelessWidget {
  const SyncServerTileAndroid(this.viewModel, {super.key});

  final SyncSetupViewModel viewModel;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: const GroupedListIcon(Icons.dns_outlined),
    title: Text(viewModel.server!.host),
    subtitle: Text(context.l10n.syncServerPinned),
    trailing: TextButton(
      onPressed: viewModel.back,
      child: Text(context.l10n.backupImportChange),
    ),
    contentPadding: const EdgeInsetsDirectional.only(start: 16, end: 8),
  );
}

class SyncPasswordFieldAndroid extends StatelessWidget {
  const SyncPasswordFieldAndroid(
    this.form, {
    super.key,
    this.help,
    required this.onNext,
  });

  final SyncSetupFormState form;
  final String? help;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final viewModel = form.viewModel;
    return TextField(
      key: const ValueKey('password'),
      controller: form.password,
      focusNode: form.passwordFocus,
      obscureText: viewModel.obscurePassword,
      enableSuggestions: false,
      autocorrect: false,
      textInputAction: TextInputAction.next,
      onChanged: viewModel.setPassword,
      // The default would focus the visibility button first.
      onEditingComplete: onNext,
      decoration: syncDecorationAndroid(
        label: context.l10n.createVaultPasswordLabel,
        icon: Icons.lock_outline,
        help: help,
        error: form.passwordError,
        suffixIcon: VisibilityButtonAndroid(
          obscured: viewModel.obscurePassword,
          onPressed: viewModel.toggleObscurePassword,
        ),
      ),
    );
  }
}

/// The last field. Its keyboard also finishes the page.
class SyncDeviceNameFieldAndroid extends StatelessWidget {
  const SyncDeviceNameFieldAndroid(this.form, {super.key});

  final SyncSetupFormState form;

  @override
  Widget build(BuildContext context) => TextField(
    key: const ValueKey('deviceName'),
    controller: form.deviceName,
    focusNode: form.deviceNameFocus,
    textCapitalization: TextCapitalization.words,
    textInputAction: TextInputAction.done,
    inputFormatters: [LengthLimitingTextInputFormatter(maxDeviceNameLength)],
    onChanged: form.viewModel.setDeviceName,
    onSubmitted: (_) => form.finish?.call(),
    decoration: syncDecorationAndroid(
      label: context.l10n.syncSetupName,
      icon: Icons.smartphone,
      help: context.l10n.syncSetupNameHelp,
      error: null,
    ),
  );
}

/// Introduces a step.
class SyncLeadAndroid extends StatelessWidget {
  const SyncLeadAndroid(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text(
        text,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
