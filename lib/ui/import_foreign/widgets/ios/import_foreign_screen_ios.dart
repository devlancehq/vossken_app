import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../domain/models/import_foreign/column_kind.dart';
import '../../../../domain/models/import_foreign/foreign_app.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/item_icons.dart';
import '../../../core/item_letters.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/info_card.dart';
import '../../../core/ui/ios/action_button_ios.dart';
import '../../../core/ui/ios/error_dialog_ios.dart';
import '../../../core/ui/ios/field_section_ios.dart';
import '../../../core/ui/ios/icon_list_tile_ios.dart';
import '../../../core/ui/ios/modal_sheet_ios.dart';
import '../../../core/ui/ios/page_note_ios.dart';
import '../../../core/ui/ios/password_field_ios.dart';
import '../../../core/ui/ios/section_caption_ios.dart';
import '../../../core/ui/ios/sheet_header_ios.dart';
import '../../../core/ui/ios/step_page_ios.dart';
import '../../../core/ui/ios/task_page_ios.dart';
import '../../../core/ui/ios/titled_list_ios.dart';
import '../../view_models/import_foreign_viewmodel.dart';
import '../export_steps.dart';
import '../import_foreign_form.dart';
import '../import_foreign_text.dart';

class ImportForeignScreenIos extends StatelessWidget {
  const ImportForeignScreenIos({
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
    onError: showErrorIos,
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
    Widget row(ForeignApp app) => IconListTileIos(
      icon: CupertinoIcons.table,
      circled: true,
      letters: app == ForeignApp.generic ? null : itemLetters(app.label(l10n)),
      title: app.label(l10n),
      subtitle: app == ForeignApp.generic ? l10n.foreignImportCsvText : null,
      onTap: () => form.viewModel.chooseApp(app),
    );
    return StepPageIos(
      title: l10n.foreignImportTitle,
      isStart: true,
      children: [
        PageNoteIos(
          icon: CupertinoIcons.folder_badge_plus,
          l10n.foreignImportLead,
        ),
        TitledListIos(
          title: l10n.foreignImportBrowsers,
          children: [for (final app in foreignBrowsers) row(app)],
        ),
        TitledListIos(
          title: l10n.foreignImportManagers,
          children: [for (final app in foreignPasswordManagers) row(app)],
        ),
        TitledListIos(
          title: l10n.foreignImportOthers,
          children: [row(ForeignApp.generic)],
        ),
        InfoCard(
          message: l10n.foreignImportBackupNote,
          style: IosTheme.infoCardStyle(context),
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
    final way = form.exportWay;
    return StepPageIos(
      title: form.exportTitle,
      bottom: switch (way) {
        ExportWay.sent => null,
        ExportWay.otherApp => ActionButtonIos(
          label: l10n.foreignImportFromSafari,
          onPressed: form.importFromSafari,
        ),
        _ => ActionButtonIos(
          label: l10n.foreignImportChooseFile,
          onPressed: form.pick,
        ),
      },
      children: [
        if (form.problem case final problem?)
          Semantics(
            liveRegion: true,
            child: SectionCaptionIos(
              problem,
              color: CupertinoColors.systemRed.resolveFrom(context),
              icon: CupertinoIcons.exclamationmark_circle,
            ),
          ),
        ...switch (way) {
          ExportWay.sent => [
            _Steps(title: form.directIn, steps: form.directSteps),
            InfoCard(
              message: l10n.foreignImportOnlyOne,
              style: IosTheme.infoCardStyle(context),
            ),
            PageNoteIos(
              icon: CupertinoIcons.lock_shield,
              l10n.foreignImportDirectNote,
            ),
          ],
          ExportWay.otherApp => [
            InfoCard(
              message: form.outdatedText,
              style: IosTheme.infoCardStyle(context),
            ),
          ],
          _ => [
            _Steps(title: form.exportIn, steps: form.exportSteps),
            InfoCard(
              message: form.plainTextWarning,
              tone: InfoCardTone.warning,
              style: IosTheme.infoCardStyle(context),
            ),
            PageNoteIos(icon: CupertinoIcons.lock_shield, form.privacyNote),
          ],
        },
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
    final text = CupertinoTheme.of(context).textTheme;
    return TitledListIos(
      title: title,
      dividerInset: 40,
      children: [
        for (final (index, step) in steps.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 11,
            ),
            child: Row(
              spacing: 12,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: CupertinoColors.systemFill.resolveFrom(context),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${index + 1}',
                    textScaler: TextScaler.noScaling,
                    style: text.footnote.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(step.title, style: text.textStyle),
                      Text(
                        step.text,
                        style: text.subheadline.copyWith(
                          color: CupertinoColors.secondaryLabel.resolveFrom(
                            context,
                          ),
                        ),
                      ),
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
    return StepPageIos(
      title: l10n.foreignImportOpenTitle,
      bottom: ActionButtonIos(
        label: l10n.foreignImportOpenAction,
        onPressed: form.openFile,
        busy: viewModel.openFile.running,
      ),
      children: [
        _File(form),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            FieldSectionIos(
              key: const ValueKey('password'),
              label: l10n.foreignImportPassword,
              error: form.passwordError,
              child: PasswordFieldIos(
                label: l10n.foreignImportPassword,
                controller: form.password,
                focusNode: form.passwordFocus,
                obscured: viewModel.obscurePassword,
                onToggleObscured: viewModel.toggleObscurePassword,
                onChanged: viewModel.setPassword,
                textInputAction: TextInputAction.done,
                onEditingComplete: () {
                  form.passwordFocus.unfocus();
                  form.openFile?.call();
                },
              ),
            ),
            if (form.passwordError == null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: SectionCaptionIos(
                  l10n.foreignImportPasswordHelp(form.appName),
                ),
              ),
          ],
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
    final current = viewModel.columns[index].kind;
    final kind = await showModalSheetIos<ColumnKind>(
      context: context,
      header: SheetHeaderIos(
        leading: Builder(
          builder: (context) => BarTextButtonIos(
            label: context.l10n.cancelAction,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        title: form.columnName(index),
      ),
      builder: (context) => CupertinoListSection.insetGrouped(
        additionalDividerMargin: IconListTileIos.additionalDividerMargin,
        children: [
          for (final kind in ColumnKind.values)
            Semantics(
              selected: kind == current,
              child: IconListTileIos(
                icon: kind.icon?.ios ?? CupertinoIcons.nosign,
                title: kind.label(context.l10n),
                subtitle: null,
                showChevron: false,
                trailing: kind == current
                    ? const Icon(CupertinoIcons.check_mark, size: 20)
                    : null,
                onTap: () => Navigator.of(context).pop(kind),
              ),
            ),
        ],
      ),
    );
    if (kind != null && context.mounted) viewModel.setColumnKind(index, kind);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = form.viewModel;
    return StepPageIos(
      title: l10n.foreignImportColumnsTitle,
      bottom: ActionButtonIos(
        label: l10n.continueAction,
        onPressed: form.applyColumns,
        busy: viewModel.applyColumns.running,
      ),
      children: [
        _File(form),
        TitledListIos(
          title: l10n.foreignImportColumns,
          children: [
            for (final (index, column) in viewModel.columns.indexed) ...[
              IconListTileIos(
                icon: column.kind.icon?.ios ?? CupertinoIcons.nosign,
                title: form.columnName(index),
                subtitle: '→ ${column.label(l10n)}',
                onTap: () => unawaited(_pickKind(context, index)),
              ),
              if (column.kind == ColumnKind.text)
                Semantics(
                  label: l10n.foreignImportHideColumn(form.columnName(index)),
                  child: CupertinoListTile(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      64,
                      6,
                      16,
                      6,
                    ),
                    title: ExcludeSemantics(
                      child: Text(l10n.foreignImportHideValue, maxLines: 2),
                    ),
                    trailing: CupertinoSwitch(
                      value: column.hide,
                      onChanged: (hide) =>
                          viewModel.setColumnHidden(index, hide),
                    ),
                  ),
                ),
            ],
          ],
        ),
        PageNoteIos(
          icon: CupertinoIcons.eye_slash,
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
    return StepPageIos(
      title: l10n.foreignImportCheckTitle,
      bottom: ActionButtonIos(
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
          PageNoteIos(
            icon: CupertinoIcons.folder_badge_plus,
            l10n.foreignImportFolderNote(preview.folderName),
          ),
        ] else
          InfoCard(
            message: form.nothingText,
            style: IosTheme.infoCardStyle(context),
          ),
        if (wontAdd.isNotEmpty)
          _Counts(title: l10n.foreignImportWontAdd, counts: wontAdd),
        if (form.passkeyNote case final note?)
          PageNoteIos(
            icon: CupertinoIcons.person_crop_circle_badge_checkmark,
            note,
          ),
        if (form.totpNote case final note?)
          InfoCard(
            message: note,
            tone: InfoCardTone.warning,
            style: IosTheme.infoCardStyle(context),
          ),
      ],
    );
  }
}

class _Importing extends StatelessWidget {
  const _Importing();

  @override
  Widget build(BuildContext context) => TaskPageIos(
    title: context.l10n.foreignImportRunning,
    text: context.l10n.foreignImportRunningText,
    children: const [
      Padding(
        padding: EdgeInsets.all(24),
        child: CupertinoActivityIndicator(radius: 14),
      ),
    ],
  );
}

class _Done extends StatelessWidget {
  const _Done(this.form);

  final ImportForeignFormState form;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = form.viewModel;
    return TaskPageIos(
      title: l10n.foreignImportDone,
      text: form.doneText,
      bottom: ActionButtonIos(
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
            style: IosTheme.infoCardStyle(context),
          )
        else if (viewModel.isDeleted)
          InfoCard(
            message: l10n.foreignImportDeleted,
            style: IosTheme.infoCardStyle(context),
          )
        else
          InfoCard(
            message: viewModel.isDeleteRefused
                ? l10n.foreignImportDeleteFailed
                : form.deleteWarning,
            tone: InfoCardTone.warning,
            style: IosTheme.infoCardStyle(context),
          ),
        if (viewModel.canDelete)
          ActionButtonIos.secondary(
            label: l10n.foreignImportDeleteAction,
            icon: CupertinoIcons.trash,
            onPressed: form.deleteExport,
          ),
      ],
    );
  }
}

class _File extends StatelessWidget {
  const _File(this.form);

  final ImportForeignFormState form;

  @override
  Widget build(BuildContext context) => CupertinoListSection.insetGrouped(
    margin: EdgeInsets.zero,
    topMargin: 0,
    children: [
      IconListTileIos(
        icon: CupertinoIcons.doc_text,
        title: form.fileName,
        titleLines: 3,
        subtitle: form.fileDetails,
        trailing: form.viewModel.isReceived
            ? null
            : CupertinoButton(
                padding: const EdgeInsetsDirectional.only(start: 12),
                onPressed: form.pick,
                child: Text(
                  context.l10n.backupImportChange,
                  style: const TextStyle(fontSize: 15),
                ),
              ),
      ),
    ],
  );
}

class _Counts extends StatelessWidget {
  const _Counts({required this.title, required this.counts});

  final String title;
  final List<(ForeignCount, int)> counts;

  static IconData? _icon(ForeignCount count) => switch (count) {
    ForeignCount.logins => CupertinoIcons.pencil_ellipsis_rectangle,
    ForeignCount.cards => CupertinoIcons.creditcard,
    ForeignCount.notes => CupertinoIcons.text_alignleft,
    ForeignCount.keys => CupertinoIcons.lock_shield,
    ForeignCount.folders => CupertinoIcons.folder,
    ForeignCount.passkeys => CupertinoIcons.person_crop_circle_badge_checkmark,
    ForeignCount.attachments => CupertinoIcons.paperclip,
    ForeignCount.identities => CupertinoIcons.person_crop_square,
    ForeignCount.other => CupertinoIcons.question_circle,
    ForeignCount.badRows => CupertinoIcons.minus_circle,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final hasIcons = counts.any((count) => _icon(count.$1) != null);
    return TitledListIos(
      title: title,
      dividerInset: hasIcons ? 36 : 0,
      children: [
        for (final (count, value) in counts)
          MergeSemantics(
            child: CupertinoListTile(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 11,
              ),
              leadingSize: 24,
              leadingToTitle: 12,
              leading: _icon(count) == null
                  ? null
                  : Icon(
                      _icon(count),
                      size: 20,
                      color: CupertinoTheme.of(context).primaryColor,
                    ),
              title: Text(count.label(context.l10n), maxLines: 3),
              additionalInfo: Text('$value'),
            ),
          ),
      ],
    );
  }
}
