import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../domain/models/backup/export_result.dart';
import '../../../../domain/models/backup/import_mode.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/icon_note.dart';
import '../../../core/ui/info_card.dart';
import '../../../core/ui/ios/action_button_ios.dart';
import '../../../core/ui/ios/bottom_bar_ios.dart';
import '../../../core/ui/ios/error_dialog_ios.dart';
import '../../../core/ui/ios/field_section_ios.dart';
import '../../../core/ui/ios/icon_list_tile_ios.dart';
import '../../../core/ui/ios/option_tile_ios.dart';
import '../../../core/ui/ios/password_field_ios.dart';
import '../../../core/ui/ios/secret_key_field_ios.dart';
import '../../../core/ui/ios/section_caption_ios.dart';
import '../../../core/ui/ios/sheet_header_ios.dart';
import '../../../core/ui/ios/small_button_ios.dart';
import '../../../core/ui/ios/task_page_ios.dart';
import '../../view_models/backup_import_viewmodel.dart';
import '../backup_import_form.dart';
import '../settings_text.dart';

class BackupImportScreenIos extends StatelessWidget {
  const BackupImportScreenIos({super.key, required this.viewModel});

  final BackupImportViewModel viewModel;

  static Future<bool?> _confirm(BuildContext context, String fileName) =>
      showCupertinoDialog<bool>(
        context: context,
        builder: (context) {
          final l10n = context.l10n;
          return CupertinoAlertDialog(
            title: Text(l10n.backupImportReplaceTitle),
            content: Text(l10n.backupImportReplaceConfirm(fileName)),
            actions: [
              CupertinoDialogAction(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.cancelAction),
              ),
              CupertinoDialogAction(
                isDestructiveAction: true,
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
    onError: showErrorIos,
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
    await showMessageIos(
      context,
      title: l10n.backupExportDone,
      message: result.warning(l10n) ?? l10n.backupExportDoneText,
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = CupertinoTheme.of(context).textTheme;
    final l10n = context.l10n;
    final viewModel = form.viewModel;
    final hasFile = viewModel.info != null;
    final supporting = IosTheme.supportingText.resolveFrom(context);
    Widget caption(String text) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: SectionCaptionIos(text),
    );
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: CupertinoNavigationBar(
        transitionBetweenRoutes: false,
        padding: EdgeInsetsDirectional.zero,
        leading: BarTextButtonIos(
          label: l10n.cancelAction,
          onPressed: () => Navigator.of(context).pop(),
        ),
        middle: Text(l10n.backupImportTitle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    if (!hasFile)
                      Text(
                        l10n.backupImportLead,
                        style: text.subheadline.copyWith(color: supporting),
                      ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 6,
                      children: [
                        CupertinoListSection.insetGrouped(
                          margin: EdgeInsets.zero,
                          topMargin: 0,
                          children: [
                            if (hasFile)
                              IconListTileIos(
                                icon: CupertinoIcons.doc_text,
                                title: viewModel.fileName,
                                titleLines: 3,
                                subtitle: form.fileDetails,
                                trailing: CupertinoButton(
                                  padding: const EdgeInsetsDirectional.only(
                                    start: 12,
                                  ),
                                  onPressed: form.pick,
                                  child: Text(
                                    l10n.backupImportChange,
                                    style: const TextStyle(fontSize: 15),
                                  ),
                                ),
                              )
                            else
                              IconListTileIos(
                                icon: CupertinoIcons.square_arrow_down,
                                title: l10n.backupImportChoose,
                                subtitle: l10n.backupImportChooseText,
                                onTap: form.pick,
                              ),
                          ],
                        ),
                        if (form.fileError case final error?)
                          Semantics(
                            liveRegion: true,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: SectionCaptionIos(
                                error,
                                color: CupertinoColors.systemRed.resolveFrom(
                                  context,
                                ),
                                icon: CupertinoIcons.exclamationmark_circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (hasFile) ...[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 6,
                        children: [
                          FieldSectionIos(
                            key: const ValueKey('password'),
                            label: l10n.backupImportPassword,
                            error: form.passwordError,
                            child: PasswordFieldIos(
                              label: l10n.backupImportPassword,
                              controller: form.password,
                              focusNode: form.passwordFocus,
                              obscured: viewModel.obscurePassword,
                              onToggleObscured:
                                  viewModel.toggleObscurePassword,
                              onChanged: viewModel.setPassword,
                              textInputAction: viewModel.needsSecretKey
                                  ? TextInputAction.next
                                  : TextInputAction.done,
                              onEditingComplete: viewModel.needsSecretKey
                                  ? form.secretKeyFocus.requestFocus
                                  : form.passwordFocus.unfocus,
                            ),
                          ),
                          if (form.passwordHelp case final help?
                              when form.passwordError == null)
                            caption(help),
                        ],
                      ),
                      if (viewModel.needsSecretKey)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 6,
                          children: [
                            FieldSectionIos(
                              key: const ValueKey('secretKey'),
                              label: l10n.backupImportSecretKey,
                              error: form.secretKeyError,
                              child: SecretKeyFieldIos(
                                label: l10n.backupImportSecretKey,
                                controller: form.secretKey,
                                focusNode: form.secretKeyFocus,
                                onChanged: viewModel.setSecretKey,
                                onEditingComplete: form.secretKeyFocus.unfocus,
                              ),
                            ),
                            if (form.secretKeyError == null)
                              caption(l10n.backupImportKeysHelp),
                          ],
                        ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 6,
                        children: [
                          Semantics(
                            header: true,
                            child: caption(
                              l10n.backupImportMode.toUpperCase(),
                            ),
                          ),
                          CupertinoListSection.insetGrouped(
                            margin: EdgeInsets.zero,
                            topMargin: 0,
                            dividerMargin: 16,
                            additionalDividerMargin: 0,
                            children: [
                              for (final mode in ImportMode.values)
                                OptionTileIos(
                                  label: form.modeTitle(mode),
                                  details: form.modeText(mode),
                                  selected: mode == viewModel.mode,
                                  onTap: () => viewModel.setMode(mode),
                                ),
                            ],
                          ),
                        ],
                      ),
                      Center(
                        child: SmallButtonIos.plain(
                          icon: CupertinoIcons.square_arrow_up,
                          label: l10n.backupExportFirst,
                          onPressed: () => unawaited(_export(context)),
                        ),
                      ),
                      IconNote(
                        icon: CupertinoIcons.lock_shield,
                        text: l10n.backupImportKeysStay,
                        style: text.footnote.copyWith(color: supporting),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (hasFile)
            BottomBarIos(
              child: ActionButtonIos(
                label: form.action,
                isDestructive: form.isReplacing,
                onPressed: form.submit,
              ),
            ),
        ],
      ),
    );
  }
}

class _Running extends StatelessWidget {
  const _Running(this.form);

  final BackupImportFormState form;

  @override
  Widget build(BuildContext context) {
    final text = CupertinoTheme.of(context).textTheme;
    return TaskPageIos(
      title: form.runningTitle,
      text: context.l10n.backupImportRunningText,
      children: [
        CupertinoListSection.insetGrouped(
          margin: EdgeInsets.zero,
          topMargin: 0,
          additionalDividerMargin: 36,
          children: [
            for (final (name, state) in form.steps)
              CupertinoListTile(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 11,
                ),
                leadingSize: 22,
                leading: switch (state) {
                  ImportStepState.done => Icon(
                    CupertinoIcons.checkmark_circle,
                    size: 22,
                    color: IosTheme.infoCardStyle(context).colors.success,
                  ),
                  ImportStepState.running =>
                    const CupertinoActivityIndicator(),
                  ImportStepState.waiting => Icon(
                    CupertinoIcons.circle,
                    size: 22,
                    color: CupertinoColors.tertiaryLabel.resolveFrom(context),
                  ),
                },
                title: Text(name, maxLines: 2),
              ),
          ],
        ),
        if (form.progressText case final progress?)
          Text(
            progress,
            textAlign: TextAlign.center,
            style: text.footnote.copyWith(
              color: IosTheme.supportingText.resolveFrom(context),
            ),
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
    final l10n = context.l10n;
    final changes = form.changes;
    return TaskPageIos(
      title: form.doneTitle,
      text: form.doneText,
      bottom: ActionButtonIos(
        label: l10n.doneAction,
        onPressed: () => Navigator.of(context).pop(),
      ),
      children: [
        if (changes.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              Semantics(
                header: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: SectionCaptionIos(
                    l10n.backupImportChanges.toUpperCase(),
                  ),
                ),
              ),
              CupertinoListSection.insetGrouped(
                margin: EdgeInsets.zero,
                topMargin: 0,
                dividerMargin: 16,
                additionalDividerMargin: 0,
                children: [
                  for (final (name, count) in changes)
                    MergeSemantics(
                      child: CupertinoListTile(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 11,
                        ),
                        title: Text(name, maxLines: 3),
                        additionalInfo: Text('$count'),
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
            style: IosTheme.infoCardStyle(context),
          ),
        if (form.deletedHere case final text?) ...[
          InfoCard(message: text, style: IosTheme.infoCardStyle(context)),
          ActionButtonIos.secondary(
            label: l10n.backupImportBringBack,
            icon: CupertinoIcons.arrow_uturn_left,
            onPressed: form.restoreDeleted,
          ),
        ],
      ],
    );
  }
}
