import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show CircularProgressIndicator;
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/backup/import_mode.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/themes/colors.dart';
import '../../../core/themes/desktop_theme.dart';
import '../../../core/ui/desktop/dialog_desktop.dart';
import '../../../core/ui/desktop/error_toast_desktop.dart';
import '../../../core/ui/desktop/grouped_list_desktop.dart';
import '../../../core/ui/desktop/password_field_desktop.dart';
import '../../../core/ui/desktop/secret_key_field_desktop.dart';
import '../../../core/ui/desktop/task_page_desktop.dart';
import '../../view_models/backup_import_viewmodel.dart';
import '../backup_import_form.dart';
import '../settings_text.dart';
import 'backup_export_dialog_desktop.dart';

/// Takes the place of the settings next to the sidebar.
class BackupImportScreenDesktop extends StatelessWidget {
  const BackupImportScreenDesktop({super.key, required this.viewModel});

  final BackupImportViewModel viewModel;

  static Future<bool?> _confirm(BuildContext context, String fileName) =>
      showDialogDesktop<bool>(
        context: context,
        barrierLabel: context.l10n.cancelAction,
        builder: (context) => _ReplaceDialog(fileName: fileName),
      );

  @override
  Widget build(BuildContext context) => BackupImportForm(
    viewModel: viewModel,
    confirmReplace: _confirm,
    onError: showErrorDesktop,
    builder: (context, form) => form.isDone
        ? _Done(form)
        : form.isRunning
        ? _Running(form)
        : _Form(form),
  );
}

Future<void> _export(BuildContext context) async {
  final result = await showBackupExportDialogDesktop(context);
  if (result == null || !context.mounted) return;
  final l10n = context.l10n;
  showMessageDesktop(context, result.warning(l10n) ?? l10n.backupExportDone);
}

class _Form extends StatelessWidget {
  const _Form(this.form);

  final BackupImportFormState form;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final viewModel = form.viewModel;
    final hasFile = viewModel.info != null;
    return TaskPageDesktop(
      onBack: () => context.go(Routes.settings),
      title: l10n.backupImportTitle,
      text: hasFile ? null : l10n.backupImportLead,
      children: [
        GroupedListDesktop(
          children: [
            if (hasFile)
              GroupedRowDesktop(
                icon: LucideIcons.fileText,
                title: viewModel.fileName,
                details: form.fileDetails,
                trailing: ShadButton.outline(
                  enabled: form.pick != null,
                  onPressed: form.pick,
                  child: Text(l10n.backupImportChange),
                ),
              )
            else
              GroupedRowDesktop(
                icon: LucideIcons.archiveRestore,
                title: l10n.backupImportChoose,
                details: l10n.backupImportChooseText,
                trailing: const Icon(LucideIcons.chevronRight, size: 16),
                onPressed: form.pick ?? () {},
              ),
          ],
        ),
        if (form.fileError case final error?)
          Semantics(
            liveRegion: true,
            child: ShadAlert.destructive(
              icon: const Icon(LucideIcons.circleAlert),
              description: Text(error),
            ),
          ),
        if (hasFile) ...[
          PasswordFieldDesktop(
            key: const ValueKey('password'),
            label: l10n.backupImportPassword,
            controller: form.password,
            focusNode: form.passwordFocus,
            autofocus: true,
            obscured: viewModel.obscurePassword,
            textInputAction: viewModel.needsSecretKey
                ? TextInputAction.next
                : TextInputAction.done,
            onChanged: viewModel.setPassword,
            onEditingComplete: viewModel.needsSecretKey
                ? form.secretKeyFocus.requestFocus
                : form.passwordFocus.unfocus,
            onToggleObscured: viewModel.toggleObscurePassword,
            help: form.passwordHelp,
            error: form.passwordError,
          ),
          if (viewModel.needsSecretKey)
            SecretKeyFieldDesktop(
              key: const ValueKey('secretKey'),
              label: l10n.backupImportSecretKey,
              controller: form.secretKey,
              focusNode: form.secretKeyFocus,
              onChanged: viewModel.setSecretKey,
              onEditingComplete: form.secretKeyFocus.unfocus,
              help: l10n.backupImportKeysHelp,
              error: form.secretKeyError,
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.backupImportMode,
                  style: DesktopTheme.captionStyle(
                    context,
                  ).copyWith(fontWeight: FontWeight.w500),
                ),
              ),
              ShadRadioGroup<ImportMode>(
                initialValue: viewModel.mode,
                // Gives the cards the full width, one per run.
                axis: Axis.horizontal,
                runSpacing: 8,
                onChanged: (mode) => viewModel.setMode(mode!),
                items: [
                  for (final mode in ImportMode.values)
                    GestureDetector(
                      onTap: () => viewModel.setMode(mode),
                      excludeFromSemantics: true,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: colors.card,
                          border: Border.all(
                            color: mode == viewModel.mode
                                ? colors.primary
                                : colors.border,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ShadRadio<ImportMode>(
                          value: mode,
                          label: Text(form.modeTitle(mode)),
                          sublabel: Text(form.modeText(mode)),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          ShadAlert(
            icon: const Icon(LucideIcons.keyRound),
            description: Text(l10n.backupImportKeysStay),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ShadButton.raw(
                variant: form.isReplacing
                    ? ShadButtonVariant.destructive
                    : ShadButtonVariant.primary,
                enabled: form.submit != null,
                onPressed: form.submit,
                child: Text(form.action),
              ),
              ShadButton.outline(
                onPressed: () => unawaited(_export(context)),
                child: Flexible(
                  child: Text(
                    l10n.backupExportFirst,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Running extends StatelessWidget {
  const _Running(this.form);

  final BackupImportFormState form;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    return TaskPageDesktop(
      title: form.runningTitle,
      text: context.l10n.backupImportRunningText,
      children: [
        ShadProgress(value: form.viewModel.progressValue, minHeight: 6),
        if (form.progressText case final text?)
          Text(text, style: DesktopTheme.captionStyle(context)),
        GroupedListDesktop(
          children: [
            for (final (name, state) in form.steps)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  spacing: 14,
                  children: [
                    SizedBox.square(
                      dimension: 16,
                      child: switch (state) {
                        ImportStepState.done => Icon(
                          LucideIcons.circleCheck,
                          size: 16,
                          color: context.vossken.success,
                        ),
                        ImportStepState.running => CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.primary,
                        ),
                        ImportStepState.waiting => Icon(
                          LucideIcons.circle,
                          size: 16,
                          color: colors.mutedForeground,
                        ),
                      },
                    ),
                    Expanded(child: Text(name, style: theme.textTheme.small)),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Done extends StatelessWidget {
  const _Done(this.form);

  final BackupImportFormState form;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final vossken = context.vossken;
    final l10n = context.l10n;
    final changes = form.changes;
    return TaskPageDesktop(
      title: form.doneTitle,
      text: form.doneText,
      children: [
        if (changes.isNotEmpty)
          GroupedListDesktop(
            title: l10n.backupImportChanges,
            children: [
              for (final (name, count) in changes)
                MergeSemantics(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      spacing: 16,
                      children: [
                        Expanded(
                          child: Text(name, style: theme.textTheme.small),
                        ),
                        Text('$count', style: theme.textTheme.muted),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        for (final warning in form.warnings)
          ShadAlert(
            icon: const Icon(LucideIcons.triangleAlert),
            iconColor: vossken.warning,
            decoration: ShadDecoration(
              border: ShadBorder.all(color: vossken.warningFill),
            ),
            descriptionStyle: theme.textTheme.muted.copyWith(
              color: vossken.onWarningContainer,
            ),
            description: Text(warning),
          ),
        if (form.deletedHere case final text?)
          ShadAlert(
            icon: const Icon(LucideIcons.info),
            description: Text(text),
          ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ShadButton(
              onPressed: () => context.go(Routes.settings),
              child: Text(l10n.doneAction),
            ),
            if (form.deletedHere != null)
              ShadButton.outline(
                leading: const Icon(LucideIcons.undo2, size: 16),
                enabled: form.restoreDeleted != null,
                onPressed: form.restoreDeleted,
                child: Text(l10n.backupImportBringBack),
              ),
          ],
        ),
      ],
    );
  }
}

/// Closes with true if the vault can be replaced.
class _ReplaceDialog extends StatelessWidget {
  const _ReplaceDialog({required this.fileName});

  final String fileName;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final l10n = context.l10n;
    return ShadDialog(
      closeIcon: const SizedBox.shrink(),
      title: Row(
        spacing: 12,
        children: [
          Icon(
            LucideIcons.archiveRestore,
            size: 20,
            color: theme.colorScheme.destructive,
          ),
          Expanded(child: Text(l10n.backupImportReplaceTitle)),
        ],
      ),
      description: Text(l10n.backupImportReplaceConfirm(fileName)),
      child: OverflowBar(
        alignment: MainAxisAlignment.end,
        overflowAlignment: OverflowBarAlignment.end,
        spacing: 8,
        overflowSpacing: 8,
        children: [
          ShadButton.outline(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancelAction),
          ),
          ShadButton.destructive(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.backupImportReplaceAction),
          ),
        ],
      ),
    );
  }
}
