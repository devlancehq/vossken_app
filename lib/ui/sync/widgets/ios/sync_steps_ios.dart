import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../../../../domain/models/sync/sync_device.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/info_card.dart';
import '../../../core/ui/ios/action_button_ios.dart';
import '../../../core/ui/ios/field_section_ios.dart';
import '../../../core/ui/ios/icon_list_tile_ios.dart';
import '../../../core/ui/ios/page_note_ios.dart';
import '../../../core/ui/ios/password_field_ios.dart';
import '../../../core/ui/ios/section_caption_ios.dart';
import '../../../core/ui/ios/small_button_ios.dart';
import '../../../core/ui/ios/step_page_ios.dart';
import '../../../core/ui/ios/text_field_ios.dart';
import '../../../core/ui/ios/titled_list_ios.dart';
import '../../view_models/sync_setup_viewmodel.dart';
import '../sync_setup_form.dart';

/// Asks for the server that this device connects with.
class SyncServerStepIos extends StatelessWidget {
  const SyncServerStepIos(this.form, {super.key, this.isStart = false});

  final SyncSetupFormState form;

  /// See [StepPageIos.isStart].
  final bool isStart;

  @override
  Widget build(BuildContext context) {
    final text = CupertinoTheme.of(context).textTheme;
    final l10n = context.l10n;
    final viewModel = form.viewModel;
    return StepPageIos(
      title: form.serverTitle,
      isStart: isStart,
      bottom: ActionButtonIos(
        label: l10n.syncSetupCheckAction,
        busy: viewModel.check.running,
        onPressed: form.check,
      ),
      children: [
        SyncLeadIos(form.serverLead),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: CupertinoColors.secondarySystemGroupedBackground
                    .resolveFrom(context),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.syncSetupLink,
                      style: text.textStyle.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.syncSetupLinkText,
                      style: text.subheadline.copyWith(
                        color: CupertinoColors.secondaryLabel.resolveFrom(
                          context,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        SmallButtonIos.tinted(
                          icon: CupertinoIcons.qrcode_viewfinder,
                          label: l10n.scanAction,
                          onPressed: () => form.scan?.call(),
                        ),
                        SmallButtonIos(
                          icon: CupertinoIcons.doc_on_clipboard,
                          label: l10n.syncSetupPasteLink,
                          onPressed: () => form.pasteLink?.call(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (form.linkError case final error?) SyncErrorIos(error),
          ],
        ),
        SyncFieldIos(
          key: const ValueKey('address'),
          label: l10n.syncSetupAddress,
          help: l10n.syncSetupAddressHelp,
          error: form.addressError,
          child: TextFieldIos(
            label: l10n.syncSetupAddress,
            icon: CupertinoIcons.link,
            controller: form.address,
            scrollPadding: syncFieldScrollPadding,
            focusNode: form.addressFocus,
            isProse: false,
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.next,
            onChanged: viewModel.setAddress,
            onEditingComplete: form.pinFocus.requestFocus,
          ),
        ),
        SyncFieldIos(
          key: const ValueKey('pin'),
          label: l10n.syncSetupPin,
          help: l10n.syncSetupPinHelp,
          error: form.pinError,
          child: TextFieldIos(
            label: l10n.syncSetupPin,
            icon: CupertinoIcons.lock_shield,
            controller: form.pin,
            scrollPadding: syncFieldScrollPadding,
            focusNode: form.pinFocus,
            isProse: false,
            textInputAction: viewModel.takesInvite
                ? TextInputAction.next
                : TextInputAction.done,
            onChanged: viewModel.setPin,
            onEditingComplete: viewModel.takesInvite
                ? form.inviteFocus.requestFocus
                : () {
                    form.pinFocus.unfocus();
                    form.check?.call();
                  },
          ),
        ),
        if (viewModel.takesInvite)
          SyncFieldIos(
            key: const ValueKey('invite'),
            label: l10n.syncSetupInvite,
            help: l10n.syncSetupInviteHelp,
            error: form.inviteError,
            child: TextFieldIos(
              label: l10n.syncSetupInvite,
              icon: CupertinoIcons.ticket,
              controller: form.invite,
              scrollPadding: syncFieldScrollPadding,
              focusNode: form.inviteFocus,
              isProse: false,
              textInputAction: TextInputAction.done,
              onChanged: viewModel.setInvite,
              onEditingComplete: () {
                form.inviteFocus.unfocus();
                form.check?.call();
              },
            ),
          ),
        InfoCard(
          message: l10n.syncSetupWarning,
          tone: InfoCardTone.warning,
          style: IosTheme.infoCardStyle(context),
        ),
      ],
    );
  }
}

/// Says that the server is the right one.
class SyncCheckedStepIos extends StatelessWidget {
  const SyncCheckedStepIos(this.form, {super.key});

  final SyncSetupFormState form;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return StepPageIos(
      title: l10n.syncSetupChecked,
      bottom: ActionButtonIos(
        label: l10n.syncSetupUseAction,
        onPressed: form.viewModel.showConfirm,
      ),
      children: [
        SyncLeadIos(l10n.syncSetupCheckedLead(form.viewModel.server!.host)),
        SyncRowsIos(
          texts: [
            l10n.syncSetupCheckedHttps,
            l10n.syncSetupCheckedPin,
            l10n.syncSetupCheckedVersion,
          ],
          icon: CupertinoIcons.checkmark_circle,
          color: context.vosskenIos.success,
        ),
        PageNoteIos(icon: CupertinoIcons.lock, l10n.syncSetupCheckedNote),
      ],
    );
  }
}

/// The checked server, with a way back to its details.
class SyncServerTileIos extends StatelessWidget {
  const SyncServerTileIos(this.viewModel, {super.key});

  final SyncSetupViewModel viewModel;

  @override
  Widget build(BuildContext context) => IconListTileIos(
    icon: CupertinoIcons.tray_2,
    title: viewModel.server!.host,
    subtitle: context.l10n.syncServerPinned,
    trailing: CupertinoButton(
      padding: const EdgeInsetsDirectional.only(start: 12),
      onPressed: viewModel.back,
      child: Text(
        context.l10n.backupImportChange,
        style: const TextStyle(fontSize: 15),
      ),
    ),
  );
}

class SyncPasswordFieldIos extends StatelessWidget {
  const SyncPasswordFieldIos(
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
    final label = context.l10n.createVaultPasswordLabel;
    final viewModel = form.viewModel;
    return SyncFieldIos(
      key: const ValueKey('password'),
      label: label,
      help: help,
      error: form.passwordError,
      child: PasswordFieldIos(
        label: label,
        controller: form.password,
        focusNode: form.passwordFocus,
        obscured: viewModel.obscurePassword,
        onToggleObscured: viewModel.toggleObscurePassword,
        onChanged: viewModel.setPassword,
        textInputAction: TextInputAction.next,
        onEditingComplete: onNext,
      ),
    );
  }
}

/// The last field. Its keyboard also finishes the page.
class SyncDeviceNameFieldIos extends StatelessWidget {
  const SyncDeviceNameFieldIos(this.form, {super.key});

  final SyncSetupFormState form;

  @override
  Widget build(BuildContext context) => SyncFieldIos(
    key: const ValueKey('deviceName'),
    label: context.l10n.syncSetupName,
    help: context.l10n.syncSetupNameHelp,
    error: null,
    child: TextFieldIos(
      label: context.l10n.syncSetupName,
      icon: CupertinoIcons.device_phone_portrait,
      controller: form.deviceName,
      focusNode: form.deviceNameFocus,
      isProse: false,
      textCapitalization: TextCapitalization.words,
      inputFormatters: [LengthLimitingTextInputFormatter(maxDeviceNameLength)],
      textInputAction: TextInputAction.done,
      onChanged: form.viewModel.setDeviceName,
      onEditingComplete: () {
        form.deviceNameFocus.unfocus();
        form.finish?.call();
      },
    ),
  );
}

/// Short facts, each with the same icon.
class SyncRowsIos extends StatelessWidget {
  const SyncRowsIos({
    super.key,
    this.title,
    required this.texts,
    required this.icon,
    this.color,
  });

  final String? title;
  final List<String> texts;
  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    final rows = [
      for (final text in texts)
        CupertinoListTile(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          leadingSize: 24,
          leadingToTitle: 12,
          leading: Icon(
            icon,
            size: 20,
            color: color ?? CupertinoTheme.of(context).primaryColor,
          ),
          title: Text(text, maxLines: 3),
        ),
    ];
    return title == null
        ? CupertinoListSection.insetGrouped(
            margin: EdgeInsets.zero,
            topMargin: 0,
            dividerMargin: 16,
            additionalDividerMargin: 36,
            children: rows,
          )
        : TitledListIos(title: title, dividerInset: 36, children: rows);
  }
}

/// Introduces a step.
class SyncLeadIos extends StatelessWidget {
  const SyncLeadIos(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: CupertinoTheme.of(context).textTheme.subheadline.copyWith(
      color: IosTheme.supportingText.resolveFrom(context),
    ),
  );
}

/// An error that is not about a single field.
class SyncErrorIos extends StatelessWidget {
  const SyncErrorIos(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: SectionCaptionIos(
        text,
        color: CupertinoColors.systemRed.resolveFrom(context),
        icon: CupertinoIcons.exclamationmark_circle,
      ),
    ),
  );
}

/// A field with help below that makes room for an error.
class SyncFieldIos extends StatelessWidget {
  const SyncFieldIos({
    super.key,
    required this.label,
    this.help,
    required this.error,
    required this.child,
  });

  final String label;
  final String? help;
  final String? error;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 6,
    children: [
      FieldSectionIos(label: label, error: error, child: child),
      if (help case final help? when error == null)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: SectionCaptionIos(help),
        ),
    ],
  );
}
