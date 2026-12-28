import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/import_foreign/column_kind.dart';
import '../../../../domain/models/import_foreign/foreign_app.dart';
import '../../../../domain/models/item/item_icon.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/item_icons.dart';
import '../../../core/item_letters.dart';
import '../../../core/ui/desktop/error_toast_desktop.dart';
import '../../../core/ui/desktop/grouped_list_desktop.dart';
import '../../../core/ui/desktop/password_field_desktop.dart';
import '../../../core/ui/desktop/task_page_desktop.dart';
import '../../../core/ui/desktop/warning_alert_desktop.dart';
import '../../view_models/import_foreign_viewmodel.dart';
import '../export_steps.dart';
import '../import_foreign_form.dart';
import '../import_foreign_text.dart';
import 'column_row_desktop.dart';

/// Takes the place of the settings next to the sidebar.
class ImportForeignScreenDesktop extends StatelessWidget {
  const ImportForeignScreenDesktop({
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
    onError: showErrorDesktop,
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
    Widget row(ForeignApp app) => GroupedRowDesktop(
      icon: LucideIcons.table,
      letters: app == ForeignApp.generic ? null : itemLetters(app.label(l10n)),
      title: app.label(l10n),
      details: app == ForeignApp.generic ? l10n.foreignImportCsvText : null,
      trailing: const Icon(LucideIcons.chevronRight, size: 16),
      onPressed: () => form.viewModel.chooseApp(app),
    );
    return TaskPageDesktop(
      onBack: () => context.go(Routes.settings),
      title: l10n.foreignImportTitle,
      text: l10n.foreignImportLead,
      children: [
        GroupedListDesktop(
          title: l10n.foreignImportBrowsers,
          children: [for (final app in foreignBrowsers) row(app)],
        ),
        GroupedListDesktop(
          title: l10n.foreignImportManagers,
          children: [for (final app in foreignPasswordManagers) row(app)],
        ),
        GroupedListDesktop(
          title: l10n.foreignImportOthers,
          children: [row(ForeignApp.generic)],
        ),
        ShadAlert(
          icon: const Icon(LucideIcons.info),
          description: Text(l10n.foreignImportBackupNote),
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
    final canBeSent = form.exportWay == ExportWay.sentOrFile;
    final chooseFile = Text(l10n.foreignImportChooseFile);
    return TaskPageDesktop(
      onBack: form.viewModel.back,
      backLabel: l10n.foreignImportTitle,
      title: form.exportTitle,
      text: null,
      children: [
        if (form.problem case final problem?)
          Semantics(
            liveRegion: true,
            child: ShadAlert.destructive(
              icon: const Icon(LucideIcons.circleAlert),
              description: Text(problem),
            ),
          ),
        if (canBeSent) ...[
          _Steps(title: form.directIn, steps: form.directSteps),
          ShadAlert(
            icon: const Icon(LucideIcons.lock),
            description: Text(l10n.foreignImportDirectNoteMac),
          ),
        ],
        _Steps(title: form.exportIn, steps: form.exportSteps),
        WarningAlertDesktop(form.plainTextWarning),
        if (!canBeSent)
          ShadAlert(
            icon: const Icon(LucideIcons.lock),
            description: Text(form.privacyNote),
          ),
        _Actions([
          if (canBeSent)
            ShadButton.outline(
              enabled: form.pick != null,
              onPressed: form.pick,
              child: chooseFile,
            )
          else
            ShadButton(
              enabled: form.pick != null,
              onPressed: form.pick,
              child: chooseFile,
            ),
        ]),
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
    final theme = ShadTheme.of(context);
    return GroupedListDesktop(
      title: title,
      children: [
        for (final (index, step) in steps.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            child: Row(
              spacing: 14,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.muted,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${index + 1}',
                    textScaler: TextScaler.noScaling,
                    style: theme.textTheme.small,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(step.title, style: theme.textTheme.small),
                      Text(step.text, style: theme.textTheme.muted),
                    ],
                  ),
                ),
              ],
            ),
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
    return TaskPageDesktop(
      onBack: viewModel.back,
      backLabel: form.exportTitle,
      title: l10n.foreignImportOpenTitle,
      text: null,
      children: [
        _File(form),
        PasswordFieldDesktop(
          key: const ValueKey('password'),
          label: l10n.foreignImportPassword,
          controller: form.password,
          focusNode: form.passwordFocus,
          autofocus: true,
          obscured: viewModel.obscurePassword,
          textInputAction: TextInputAction.done,
          onChanged: viewModel.setPassword,
          onSubmitted: (_) => form.openFile?.call(),
          onToggleObscured: viewModel.toggleObscurePassword,
          help: l10n.foreignImportPasswordHelp(form.appName),
          error: form.passwordError,
        ),
        _Actions([
          ShadButton(
            enabled: form.openFile != null,
            onPressed: form.openFile,
            child: Text(l10n.foreignImportOpenAction),
          ),
        ]),
      ],
    );
  }
}

class _Columns extends StatelessWidget {
  const _Columns(this.form);

  final ImportForeignFormState form;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = form.viewModel;
    return TaskPageDesktop(
      onBack: viewModel.back,
      backLabel: form.exportTitle,
      title: l10n.foreignImportColumnsTitle,
      text: null,
      children: [
        _File(form),
        GroupedListDesktop(
          title: l10n.foreignImportColumns,
          children: [
            for (final (index, column) in viewModel.columns.indexed) ...[
              ColumnRowDesktop(
                name: form.columnName(index),
                choice: column,
                onPicked: (kind) => viewModel.setColumnKind(index, kind),
              ),
              if (column.kind == ColumnKind.text)
                _HideSwitch(
                  label: l10n.foreignImportHideColumn(form.columnName(index)),
                  value: column.hide,
                  onChanged: (hide) => viewModel.setColumnHidden(index, hide),
                ),
            ],
          ],
        ),
        ShadAlert(
          icon: const Icon(LucideIcons.eyeOff),
          description: Text(l10n.foreignImportColumnsNote),
        ),
        _Actions([
          ShadButton(
            enabled: form.applyColumns != null,
            onPressed: form.applyColumns,
            child: Text(l10n.continueAction),
          ),
        ]),
      ],
    );
  }
}

class _HideSwitch extends StatelessWidget {
  const _HideSwitch({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(62, 10, 16, 10),
      child: Row(
        spacing: 16,
        children: [
          Expanded(
            child: Semantics(
              label: label,
              excludeSemantics: true,
              child: Text(
                context.l10n.foreignImportHideValue,
                style: ShadTheme.of(context).textTheme.muted,
              ),
            ),
          ),
          ShadSwitch(value: value, onChanged: onChanged),
        ],
      ),
    ),
  );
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
    return TaskPageDesktop(
      onBack: viewModel.back,
      backLabel: form.isCsv
          ? l10n.foreignImportColumnsTitle
          : form.exportTitle,
      title: l10n.foreignImportCheckTitle,
      text: null,
      children: [
        _File(form),
        if (viewModel.canImport) ...[
          _Counts(
            title: l10n.foreignImportWillAdd,
            counts: form.viewModel.willAdd,
          ),
          ShadAlert(
            icon: const Icon(LucideIcons.folderPlus),
            description: Text(
              l10n.foreignImportFolderNote(preview.folderName),
            ),
          ),
        ] else
          ShadAlert(
            icon: const Icon(LucideIcons.info),
            description: Text(form.nothingText),
          ),
        if (wontAdd.isNotEmpty)
          _Counts(title: l10n.foreignImportWontAdd, counts: wontAdd),
        if (form.passkeyNote case final note?)
          ShadAlert(
            icon: Icon(ItemIcon.passkey.desktop),
            description: Text(note),
          ),
        if (form.totpNote case final note?) WarningAlertDesktop(note),
        _Actions([
          ShadButton(
            enabled: form.import != null,
            onPressed: form.import,
            child: Text(l10n.foreignImportAction(preview.counts.items)),
          ),
        ]),
      ],
    );
  }
}

class _Importing extends StatelessWidget {
  const _Importing();

  @override
  Widget build(BuildContext context) => TaskPageDesktop(
    title: context.l10n.foreignImportRunning,
    text: context.l10n.foreignImportRunningText,
    children: const [ShadProgress(minHeight: 6)],
  );
}

class _Done extends StatelessWidget {
  const _Done(this.form);

  final ImportForeignFormState form;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = form.viewModel;
    return TaskPageDesktop(
      title: l10n.foreignImportDone,
      text: form.doneText,
      children: [
        _Counts(
          title: l10n.foreignImportHappened,
          counts: form.viewModel.happened,
        ),
        if (viewModel.isReceived)
          ShadAlert(
            icon: const Icon(LucideIcons.info),
            description: Text(form.keptText),
          )
        else if (viewModel.isDeleted)
          ShadAlert(
            icon: const Icon(LucideIcons.info),
            description: Text(l10n.foreignImportDeleted),
          )
        else
          WarningAlertDesktop(
            viewModel.isDeleteRefused
                ? l10n.foreignImportDeleteFailed
                : form.deleteWarning,
          ),
        _Actions([
          ShadButton(
            onPressed: form.openFolder,
            child: Text(l10n.foreignImportOpenFolder),
          ),
          if (viewModel.canDelete)
            ShadButton.outline(
              leading: const Icon(LucideIcons.trash2, size: 16),
              foregroundColor: ShadTheme.of(context).colorScheme.destructive,
              enabled: form.deleteExport != null,
              onPressed: form.deleteExport,
              child: Flexible(
                child: Text(
                  l10n.foreignImportDeleteAction,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
        ]),
      ],
    );
  }
}

class _File extends StatelessWidget {
  const _File(this.form);

  final ImportForeignFormState form;

  @override
  Widget build(BuildContext context) => GroupedListDesktop(
    children: [
      GroupedRowDesktop(
        icon: LucideIcons.fileText,
        title: form.fileName,
        details: form.fileDetails,
        trailing: form.viewModel.isReceived
            ? null
            : ShadButton.outline(
                enabled: form.pick != null,
                onPressed: form.pick,
                child: Text(context.l10n.backupImportChange),
              ),
      ),
    ],
  );
}

class _Counts extends StatelessWidget {
  const _Counts({required this.title, required this.counts});

  final String title;
  final List<(ForeignCount, int)> counts;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return GroupedListDesktop(
      title: title,
      children: [
        for (final (count, value) in counts)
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
                    child: Text(
                      count.label(context.l10n),
                      style: theme.textTheme.small,
                    ),
                  ),
                  Text('$value', style: theme.textTheme.muted),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) =>
      Wrap(spacing: 8, runSpacing: 8, children: children);
}
