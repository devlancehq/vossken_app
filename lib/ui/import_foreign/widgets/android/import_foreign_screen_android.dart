import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/import_foreign/column_kind.dart';
import '../../../../domain/models/import_foreign/foreign_app.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/item_icons.dart';
import '../../../core/item_letters.dart';
import '../../../core/themes/android_theme.dart';
import '../../../core/ui/android/bottom_button_android.dart';
import '../../../core/ui/android/error_snack_bar_android.dart';
import '../../../core/ui/android/field_error_android.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../../core/ui/android/page_note_android.dart';
import '../../../core/ui/android/step_page_android.dart';
import '../../../core/ui/android/task_page_android.dart';
import '../../../core/ui/android/titled_list_android.dart';
import '../../../core/ui/android/visibility_button_android.dart';
import '../../../core/ui/info_card.dart';
import '../../view_models/import_foreign_viewmodel.dart';
import '../export_steps.dart';
import '../import_foreign_form.dart';
import '../import_foreign_text.dart';
import 'column_kind_sheet_android.dart';

class ImportForeignScreenAndroid extends StatelessWidget {
  const ImportForeignScreenAndroid({
    super.key,
    required this.viewModel,
    required this.onOpenFolder,
  });

  final ImportForeignViewModel viewModel;
  final void Function(String id) onOpenFolder;

  @override
  Widget build(BuildContext context) => ImportForeignForm(
    viewModel: viewModel,
    onOpenFolder: onOpenFolder,
    onError: showErrorAndroid,
    builder: (context, form) => switch (form.viewModel.step) {
      ForeignImportStep.apps => _Apps(form),
      ForeignImportStep.instructions => _Instructions(form),
      ForeignImportStep.password => _Password(form),
      ForeignImportStep.columns => _Columns(form),
      ForeignImportStep.check => _Check(form),
      ForeignImportStep.importing => const _Importing(),
      ForeignImportStep.done => _Done(form),
    },
  );
}

class _Apps extends StatelessWidget {
  const _Apps(this.form);

  final ImportForeignFormState form;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget row(ForeignApp app) => ListTile(
      leading: GroupedListIcon(
        Icons.table_chart_outlined,
        letters: app == ForeignApp.generic
            ? null
            : itemLetters(app.label(l10n)),
      ),
      title: Text(app.label(l10n)),
      subtitle: app == ForeignApp.generic
          ? Text(l10n.foreignImportCsvText)
          : null,
      trailing: const Icon(Icons.chevron_right),
      onTap: () => form.viewModel.chooseApp(app),
    );
    return StepPageAndroid(
      title: l10n.foreignImportTitle,
      isStart: true,
      children: [
        PageNoteAndroid(
          icon: Icons.create_new_folder_outlined,
          l10n.foreignImportLead,
        ),
        TitledListAndroid(
          title: l10n.foreignImportBrowsers,
          children: [for (final app in foreignBrowsers) row(app)],
        ),
        TitledListAndroid(
          title: l10n.foreignImportManagers,
          children: [for (final app in foreignPasswordManagers) row(app)],
        ),
        TitledListAndroid(
          title: l10n.foreignImportOthers,
          children: [row(ForeignApp.generic)],
        ),
        InfoCard(
          message: l10n.foreignImportBackupNote,
          style: AndroidTheme.infoCardStyle(context),
        ),
      ],
    );
  }
}

class _Instructions extends StatelessWidget {
  const _Instructions(this.form);

  final ImportForeignFormState form;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isRequested = form.exportWay == ExportWay.requested;
    return StepPageAndroid(
      // The same step has two pages when the user chooses a file instead.
      key: ValueKey(isRequested),
      title: form.exportTitle,
      bottom: BottomButtonAndroid(
        label: isRequested
            ? l10n.continueAction
            : l10n.foreignImportChooseFile,
        onPressed: isRequested ? form.receive : form.pick,
      ),
      children: [
        if (form.problem case final problem?)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: FieldErrorAndroid(problem),
          ),
        if (isRequested) ...[
          _Steps(title: form.directIn, steps: form.directSteps),
          PageNoteAndroid(
            icon: Icons.cloud_off_outlined,
            l10n.foreignImportDirectNote,
          ),
          TitledListAndroid(
            title: l10n.foreignImportNotListed,
            children: [
              ListTile(
                leading: const GroupedListIcon(Icons.table_chart_outlined),
                title: Text(l10n.foreignImportUseFile),
                subtitle: Text(l10n.foreignImportUseFileText),
                trailing: const Icon(Icons.chevron_right),
                onTap: form.viewModel.isBusy ? null : form.viewModel.useFile,
              ),
            ],
          ),
        ] else ...[
          _Steps(title: form.exportIn, steps: form.exportSteps),
          InfoCard(
            message: form.plainTextWarning,
            tone: InfoCardTone.warning,
            style: AndroidTheme.infoCardStyle(context),
          ),
          PageNoteAndroid(icon: Icons.cloud_off_outlined, form.privacyNote),
          if (form.exportHint case final hint?)
            InfoCard(
              message: hint,
              style: AndroidTheme.infoCardStyle(context),
            ),
        ],
      ],
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps({required this.title, required this.steps});

  final String title;
  final List<ExportStep> steps;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return TitledListAndroid(
      title: title,
      children: [
        for (final (index, step) in steps.indexed)
          ListTile(
            leading: CircleAvatar(
              radius: 14,
              backgroundColor: colors.secondaryContainer,
              child: Text(
                '${index + 1}',
                textScaler: TextScaler.noScaling,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.onSecondaryContainer,
                ),
              ),
            ),
            title: Text(step.title),
            subtitle: Text(step.text),
          ),
      ],
    );
  }
}

class _Password extends StatelessWidget {
  const _Password(this.form);

  final ImportForeignFormState form;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = form.viewModel;
    return StepPageAndroid(
      title: l10n.foreignImportOpenTitle,
      bottom: BottomButtonAndroid(
        label: l10n.foreignImportOpenAction,
        onPressed: form.openFile,
      ),
      children: [
        _File(form),
        TextField(
          key: const ValueKey('password'),
          controller: form.password,
          focusNode: form.passwordFocus,
          obscureText: viewModel.obscurePassword,
          enableSuggestions: false,
          autocorrect: false,
          textInputAction: TextInputAction.done,
          onChanged: viewModel.setPassword,
          onSubmitted: (_) => form.openFile?.call(),
          decoration: InputDecoration(
            labelText: l10n.foreignImportPassword,
            prefixIcon: const Icon(Icons.lock_outline),
            helperText: l10n.foreignImportPasswordHelp(form.appName),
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
      ],
    );
  }
}

class _Columns extends StatelessWidget {
  const _Columns(this.form);

  final ImportForeignFormState form;

  Future<void> _pickKind(BuildContext context, int index) async {
    final viewModel = form.viewModel;
    final kind = await showColumnKindSheetAndroid(
      context,
      title: form.columnName(index),
      current: viewModel.columns[index].kind,
    );
    if (kind != null && context.mounted) viewModel.setColumnKind(index, kind);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = form.viewModel;
    return StepPageAndroid(
      title: l10n.foreignImportColumnsTitle,
      bottom: BottomButtonAndroid(
        label: l10n.continueAction,
        onPressed: form.applyColumns,
      ),
      children: [
        _File(form),
        TitledListAndroid(
          title: l10n.foreignImportColumns,
          children: [
            for (final (index, column) in viewModel.columns.indexed) ...[
              ListTile(
                leading: Icon(
                  column.kind.icon?.android ?? Icons.block,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: Text(form.columnName(index)),
                subtitle: Text('→ ${column.label(l10n)}'),
                trailing: const Icon(Icons.arrow_drop_down),
                onTap: () => unawaited(_pickKind(context, index)),
              ),
              if (column.kind == ColumnKind.text)
                Semantics(
                  label: l10n.foreignImportHideColumn(form.columnName(index)),
                  child: SwitchListTile(
                    contentPadding: const EdgeInsetsDirectional.only(
                      start: 56,
                      end: 16,
                    ),
                    title: ExcludeSemantics(
                      child: Text(l10n.foreignImportHideValue),
                    ),
                    value: column.hide,
                    onChanged: (hide) =>
                        viewModel.setColumnHidden(index, hide),
                  ),
                ),
            ],
          ],
        ),
        PageNoteAndroid(
          icon: Icons.visibility_off_outlined,
          l10n.foreignImportColumnsNote,
        ),
      ],
    );
  }
}

class _Check extends StatelessWidget {
  const _Check(this.form);

  final ImportForeignFormState form;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = form.viewModel;
    final preview = viewModel.preview!;
    final wontAdd = form.viewModel.wontAdd;
    return StepPageAndroid(
      title: l10n.foreignImportCheckTitle,
      bottom: BottomButtonAndroid(
        label: l10n.foreignImportAction(preview.counts.items),
        onPressed: form.import,
      ),
      children: [
        _File(form),
        if (viewModel.canImport) ...[
          _Counts(
            title: l10n.foreignImportWillAdd,
            counts: form.viewModel.willAdd,
          ),
          PageNoteAndroid(
            icon: Icons.create_new_folder_outlined,
            l10n.foreignImportFolderNote(preview.folderName),
          ),
        ] else
          InfoCard(
            message: form.nothingText,
            style: AndroidTheme.infoCardStyle(context),
          ),
        if (wontAdd.isNotEmpty)
          _Counts(title: l10n.foreignImportWontAdd, counts: wontAdd),
        if (form.passkeyNote case final note?)
          PageNoteAndroid(icon: Icons.fingerprint, note),
        if (form.totpNote case final note?)
          InfoCard(
            message: note,
            tone: InfoCardTone.warning,
            style: AndroidTheme.infoCardStyle(context),
          ),
      ],
    );
  }
}

class _Importing extends StatelessWidget {
  const _Importing();

  @override
  Widget build(BuildContext context) => TaskPageAndroid(
    title: context.l10n.foreignImportRunning,
    text: context.l10n.foreignImportRunningText,
    children: const [LinearProgressIndicator()],
  );
}

class _Done extends StatelessWidget {
  const _Done(this.form);

  final ImportForeignFormState form;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = form.viewModel;
    return TaskPageAndroid(
      title: l10n.foreignImportDone,
      text: form.doneText,
      bottom: BottomButtonAndroid(
        label: l10n.foreignImportOpenFolder,
        onPressed: form.openFolder,
      ),
      children: [
        _Counts(
          title: l10n.foreignImportHappened,
          counts: form.viewModel.happened,
        ),
        if (viewModel.isReceived)
          InfoCard(
            message: form.keptText,
            style: AndroidTheme.infoCardStyle(context),
          )
        else if (viewModel.isDeleted)
          InfoCard(
            message: l10n.foreignImportDeleted,
            style: AndroidTheme.infoCardStyle(context),
          )
        else
          InfoCard(
            message: viewModel.isDeleteRefused
                ? l10n.foreignImportDeleteFailed
                : form.deleteWarning,
            tone: InfoCardTone.warning,
            style: AndroidTheme.infoCardStyle(context),
          ),
        if (viewModel.canDelete)
          OutlinedButton.icon(
            onPressed: form.deleteExport,
            icon: const Icon(Icons.delete_outline),
            label: Text(l10n.foreignImportDeleteAction),
          ),
      ],
    );
  }
}

class _File extends StatelessWidget {
  const _File(this.form);

  final ImportForeignFormState form;

  @override
  Widget build(BuildContext context) => GroupedList(
    children: [
      ListTile(
        leading: const GroupedListIcon(Icons.description_outlined),
        title: Text(form.fileName),
        subtitle: Text(form.fileDetails),
        trailing: form.viewModel.isReceived
            ? null
            : TextButton(
                onPressed: form.pick,
                child: Text(context.l10n.backupImportChange),
              ),
        contentPadding: const EdgeInsetsDirectional.only(start: 16, end: 8),
      ),
    ],
  );
}

class _Counts extends StatelessWidget {
  const _Counts({required this.title, required this.counts});

  final String title;
  final List<(ForeignCount, int)> counts;

  static IconData? _icon(ForeignCount count) => switch (count) {
    ForeignCount.logins => Icons.password,
    ForeignCount.cards => Icons.credit_card,
    ForeignCount.notes => Icons.notes,
    ForeignCount.keys => Icons.key_outlined,
    ForeignCount.folders => Icons.folder_outlined,
    ForeignCount.passkeys => Icons.fingerprint,
    ForeignCount.attachments => Icons.attach_file,
    ForeignCount.identities => Icons.badge_outlined,
    ForeignCount.other => Icons.help_outline,
    ForeignCount.badRows => Icons.playlist_remove,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TitledListAndroid(
      title: title,
      children: [
        for (final (count, value) in counts)
          MergeSemantics(
            child: ListTile(
              minTileHeight: 56,
              leading: _icon(count) == null
                  ? null
                  : Icon(_icon(count), color: theme.colorScheme.primary),
              title: Text(count.label(context.l10n)),
              trailing: Text(
                '$value',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
