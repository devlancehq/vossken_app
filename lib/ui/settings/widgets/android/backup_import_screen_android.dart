import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/backup/export_result.dart';
import '../../../../domain/models/backup/import_mode.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/themes/android_theme.dart';
import '../../../core/themes/colors.dart';
import '../../../core/ui/android/bottom_button_android.dart';
import '../../../core/ui/android/error_snack_bar_android.dart';
import '../../../core/ui/android/field_error_android.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../../core/ui/android/secret_key_field_android.dart';
import '../../../core/ui/android/task_page_android.dart';
import '../../../core/ui/android/visibility_button_android.dart';
import '../../../core/ui/icon_note.dart';
import '../../../core/ui/info_card.dart';
import '../../view_models/backup_import_viewmodel.dart';
import '../backup_import_form.dart';
import '../settings_text.dart';

class BackupImportScreenAndroid extends StatelessWidget {
  const BackupImportScreenAndroid({super.key, required this.viewModel});

  final BackupImportViewModel viewModel;

  static Future<bool?> _confirm(BuildContext context, String fileName) =>
      showDialog<bool>(
        context: context,
        builder: (context) {
          final l10n = context.l10n;
          final theme = Theme.of(context);
          final error = theme.colorScheme.error;
          return AlertDialog(
            icon: Icon(Icons.settings_backup_restore, color: error),
            title: Text(
              l10n.backupImportReplaceTitle,
              textAlign: TextAlign.center,
            ),
            content: Text(l10n.backupImportReplaceConfirm(fileName)),
            contentTextStyle: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            scrollable: true,
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.cancelAction),
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: error),
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(l10n.backupImportReplaceAction),
              ),
            ],
          );
        },
      );

  @override
  Widget build(BuildContext context) => BackupImportForm(
    viewModel: viewModel,
    confirmReplace: _confirm,
    onError: showErrorAndroid,
    builder: (context, form) => form.isDone
        ? _Done(form)
        : form.isRunning
        ? _Running(form)
        : _Form(form),
  );
}

class _Form extends StatelessWidget {
  const _Form(this.form);

  final BackupImportFormState form;

  Future<void> _export(BuildContext context) async {
    final result = await context.push<ExportResult>(Routes.exportBackup);
    if (result == null || !context.mounted) return;
    final l10n = context.l10n;
    showMessageAndroid(context, result.warning(l10n) ?? l10n.backupExportDone);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final viewModel = form.viewModel;
    final hasFile = viewModel.info != null;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.backupImportTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            if (!hasFile)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  l10n.backupImportLead,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            GroupedList(
              children: [
                if (hasFile)
                  ListTile(
                    leading: const GroupedListIcon(
                      Icons.description_outlined,
                    ),
                    title: Text(viewModel.fileName),
                    subtitle: Text(form.fileDetails),
                    trailing: TextButton(
                      onPressed: form.pick,
                      child: Text(l10n.backupImportChange),
                    ),
                    contentPadding: const EdgeInsetsDirectional.only(
                      start: 16,
                      end: 8,
                    ),
                  )
                else
                  ListTile(
                    leading: const GroupedListIcon(
                      Icons.upload_file_outlined,
                    ),
                    title: Text(l10n.backupImportChoose),
                    subtitle: Text(l10n.backupImportChooseText),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: form.pick,
                  ),
              ],
            ),
            if (form.fileError case final error?)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: FieldErrorAndroid(error),
              ),
            if (hasFile) ...[
              TextField(
                key: const ValueKey('password'),
                controller: form.password,
                focusNode: form.passwordFocus,
                obscureText: viewModel.obscurePassword,
                enableSuggestions: false,
                autocorrect: false,
                textInputAction: viewModel.needsSecretKey
                    ? TextInputAction.next
                    : TextInputAction.done,
                onChanged: viewModel.setPassword,
                onEditingComplete: viewModel.needsSecretKey
                    ? form.secretKeyFocus.requestFocus
                    : form.passwordFocus.unfocus,
                decoration: InputDecoration(
                  labelText: l10n.backupImportPassword,
                  prefixIcon: const Icon(Icons.lock_outline),
                  helperText: form.passwordHelp,
                  helperMaxLines: 3,
                  error: form.passwordError == null
                      ? null
                      : FieldErrorAndroid(form.passwordError!),
                  suffixIcon: VisibilityButtonAndroid(
                    obscured: viewModel.obscurePassword,
                    onPressed: viewModel.toggleObscurePassword,
                  ),
                ),
              ),
              if (viewModel.needsSecretKey)
                SecretKeyFieldAndroid(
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
                children: [
                  GroupedListHeader(l10n.backupImportMode),
                  RadioGroup<ImportMode>(
                    groupValue: viewModel.mode,
                    onChanged: (mode) => viewModel.setMode(mode!),
                    child: GroupedList(
                      children: [
                        for (final mode in ImportMode.values)
                          RadioListTile<ImportMode>(
                            value: mode,
                            controlAffinity: ListTileControlAffinity.trailing,
                            title: Text(form.modeTitle(mode)),
                            subtitle: Text(form.modeText(mode)),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => unawaited(_export(context)),
                  icon: const Icon(Icons.download_outlined),
                  label: Text(l10n.backupExportFirst),
                ),
              ),
              IconNote(
                icon: Icons.key_outlined,
                text: l10n.backupImportKeysStay,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: hasFile
          ? BottomButtonAndroid(
              label: form.action,
              isDestructive: form.isReplacing,
              onPressed: form.submit,
            )
          : null,
    );
  }
}

class _Running extends StatelessWidget {
  const _Running(this.form);

  final BackupImportFormState form;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final supporting = theme.colorScheme.onSurfaceVariant;
    return TaskPageAndroid(
      title: form.runningTitle,
      text: context.l10n.backupImportRunningText,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            LinearProgressIndicator(value: form.viewModel.progressValue),
            if (form.progressText case final text?)
              Text(
                text,
                style: theme.textTheme.bodySmall?.copyWith(color: supporting),
              ),
          ],
        ),
        GroupedList(
          children: [
            for (final (name, state) in form.steps)
              ListTile(
                leading: SizedBox.square(
                  dimension: 24,
                  child: switch (state) {
                    ImportStepState.done => Icon(
                      Icons.check_circle_outline,
                      color: context.vossken.success,
                    ),
                    ImportStepState.running => const Padding(
                      padding: EdgeInsets.all(2),
                      child: CircularProgressIndicator(strokeWidth: 3),
                    ),
                    ImportStepState.waiting => Icon(
                      Icons.circle_outlined,
                      color: supporting,
                    ),
                  },
                ),
                title: Text(name),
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final changes = form.changes;
    return TaskPageAndroid(
      title: form.doneTitle,
      text: form.doneText,
      bottom: BottomButtonAndroid(
        label: l10n.doneAction,
        onPressed: () => Navigator.of(context).pop(),
      ),
      children: [
        if (changes.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GroupedListHeader(l10n.backupImportChanges),
              GroupedList(
                children: [
                  for (final (name, count) in changes)
                    MergeSemantics(
                      child: ListTile(
                        title: Text(name),
                        trailing: Text(
                          '$count',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        for (final warning in form.warnings)
          InfoCard(
            message: warning,
            tone: InfoCardTone.warning,
            style: AndroidTheme.infoCardStyle(context),
          ),
        if (form.deletedHere case final text?) ...[
          InfoCard(
            message: text,
            style: AndroidTheme.infoCardStyle(context),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.tonalIcon(
              onPressed: form.restoreDeleted,
              icon: const Icon(Icons.undo),
              label: Text(l10n.backupImportBringBack),
            ),
          ),
        ],
      ],
    );
  }
}
