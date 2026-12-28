import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../domain/models/backup/backup_info.dart';
import '../../../domain/models/backup/import_mode.dart';
import '../../../domain/models/backup/import_progress.dart';
import '../../../l10n/l10n.dart';
import '../../core/screen_keyboard.dart';
import '../../core/ui/command_listener.dart';
import '../view_models/backup_import_viewmodel.dart';
import 'settings_text.dart';

enum ImportStepState { waiting, running, done }

/// What the platforms have in common when a backup is imported. The page
/// goes from the form over the progress to the result. [builder] draws the
/// platform's look.
class BackupImportForm extends StatefulWidget {
  const BackupImportForm({
    super.key,
    required this.viewModel,
    required this.confirmReplace,
    required this.onError,
    required this.builder,
  });

  final BackupImportViewModel viewModel;

  /// Returns true if the vault can be replaced.
  final Future<bool?> Function(BuildContext context, String fileName)
  confirmReplace;
  final void Function(BuildContext context, Exception error) onError;
  final Widget Function(BuildContext context, BackupImportFormState form)
  builder;

  @override
  State<BackupImportForm> createState() => BackupImportFormState();
}

class BackupImportFormState extends State<BackupImportForm> {
  final password = TextEditingController();
  final secretKey = TextEditingController();
  final passwordFocus = FocusNode();
  final secretKeyFocus = FocusNode();
  BackupInfo? _shownInfo;

  BackupImportViewModel get viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    viewModel.addListener(_onChange);
  }

  @override
  void dispose() {
    viewModel.removeListener(_onChange);
    password.dispose();
    secretKey.dispose();
    passwordFocus.dispose();
    secretKeyFocus.dispose();
    super.dispose();
  }

  /// Another file has its own password.
  void _onChange() {
    if (identical(viewModel.info, _shownInfo)) return;
    _shownInfo = viewModel.info;
    password.clear();
    secretKey.clear();
  }

  bool get isRunning => viewModel.import.running;

  bool get isDone => viewModel.result != null;

  bool get isReplacing => viewModel.mode == ImportMode.replace;

  /// Null while the picker is open.
  VoidCallback? get pick => viewModel.pick.running
      ? null
      : () => unawaited(viewModel.pick.execute());

  VoidCallback? get submit =>
      viewModel.canImport && !isRunning && !viewModel.pick.running
      ? () => unawaited(_submit())
      : null;

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (isReplacing) {
      final confirmed = await widget.confirmReplace(
        context,
        viewModel.fileName,
      );
      if (confirmed != true || !mounted) return;
    }
    await viewModel.import.execute();
  }

  /// Null while it runs.
  VoidCallback? get restoreDeleted => viewModel.restoreDeleted.running
      ? null
      : () => unawaited(viewModel.restoreDeleted.execute());

  void _onImported(BuildContext context, bool isDone) {
    if (isDone || viewModel.info == null) return;
    // The keyboard would cover the message below the second field.
    if (viewModel.needsSecretKey && hasScreenKeyboard) return;
    // The fields are back after the next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final isKeyNext =
          viewModel.needsSecretKey &&
          viewModel.problem != ImportProblem.wrongKeys;
      (isKeyNext ? secretKeyFocus : passwordFocus).requestFocus();
    });
  }

  String get fileDetails {
    final l10n = context.l10n;
    final info = viewModel.info!;
    return [
      info.sameVault
          ? l10n.backupImportSameVault
          : l10n.backupImportOtherVault,
      backupDate(info.exportedAt),
      fileSize(info.bytes),
    ].join(' · ');
  }

  String? get fileError => switch (viewModel.problem) {
    ImportProblem.unusableFile => context.l10n.backupImportFileUnusable,
    ImportProblem.damagedFile => context.l10n.backupImportFileDamaged,
    _ => null,
  };

  String? get passwordHelp =>
      viewModel.needsSecretKey ? null : context.l10n.backupImportPasswordHelp;

  String? get passwordError =>
      viewModel.problem == ImportProblem.wrongKeys && !viewModel.needsSecretKey
      ? context.l10n.backupImportPasswordWrong
      : null;

  String? get secretKeyError => switch (viewModel.problem) {
    ImportProblem.wrongKeys => context.l10n.backupImportKeysWrong,
    ImportProblem.invalidSecretKey => context.l10n.unlockInvalidSecretKey,
    _ => null,
  };

  String modeTitle(ImportMode mode) => switch (mode) {
    ImportMode.merge => context.l10n.backupImportMerge,
    ImportMode.replace => context.l10n.backupImportReplace,
  };

  String modeText(ImportMode mode) => switch (mode) {
    ImportMode.merge when viewModel.info?.sameVault ?? true =>
      context.l10n.backupImportMergeText,
    ImportMode.merge => context.l10n.backupImportMergeOtherText,
    ImportMode.replace => context.l10n.backupImportReplaceText,
  };

  String get action => isReplacing
      ? context.l10n.backupImportReplaceAction
      : context.l10n.backupImportMergeAction;

  String get runningTitle => isReplacing
      ? context.l10n.backupImportReplacing
      : context.l10n.backupImportMerging;

  List<(String, ImportStepState)> get steps {
    final l10n = context.l10n;
    final current = switch (viewModel.progress.step) {
      ImportStep.idle || ImportStep.opening => 0,
      ImportStep.checking => 1,
      ImportStep.writing => 2,
    };
    return [
      for (final (index, name) in [
        l10n.backupImportStepOpen,
        l10n.backupImportStepCheck,
        if (isReplacing)
          l10n.backupImportStepReplace
        else
          l10n.backupImportStepMerge,
      ].indexed)
        (
          name,
          index < current
              ? ImportStepState.done
              : index == current
              ? ImportStepState.running
              : ImportStepState.waiting,
        ),
    ];
  }

  String? get progressText => viewModel.progressValue == null
      ? null
      : context.l10n.backupImportProgress(
          viewModel.progress.done,
          viewModel.progress.total,
        );

  String get doneTitle => isReplacing
      ? context.l10n.backupImportReplaced
      : context.l10n.backupImportMerged;

  String get doneText => isReplacing
      ? context.l10n.backupImportReplacedText
      : viewModel.wasUpToDate
      ? context.l10n.backupImportNothingNew
      : context.l10n.backupImportMergedText;

  /// What the import did, with how many items and folders.
  List<(String, int)> get changes {
    final l10n = context.l10n;
    return [
      for (final (change, count) in viewModel.changes)
        (
          switch (change) {
            ImportChange.removed => l10n.backupImportRemoved,
            ImportChange.restored => l10n.backupImportRestored,
            ImportChange.added => l10n.backupImportAdded,
            ImportChange.updated => l10n.backupImportUpdated,
            ImportChange.conflicts => l10n.backupImportConflicts,
            ImportChange.newer => l10n.backupImportNewer,
            ImportChange.unchanged => l10n.backupImportUnchanged,
            ImportChange.broughtBack => l10n.backupImportBroughtBack,
          },
          count,
        ),
    ];
  }

  List<String> get warnings {
    final l10n = context.l10n;
    return [
      for (final (warning, count) in viewModel.warnings)
        switch (warning) {
          ImportWarning.unreadable => l10n.backupImportUnreadable(count),
          ImportWarning.damagedHere => l10n.backupImportDamagedHere(count),
          ImportWarning.unsupported => l10n.backupImportUnsupported(count),
          ImportWarning.notBroughtBack => l10n.backupImportNotBroughtBack(
            count,
          ),
        },
    ];
  }

  /// Null if there is nothing to bring back.
  String? get deletedHere => viewModel.canRestoreDeleted
      ? context.l10n.backupImportDeletedHere(viewModel.result!.deletedHere)
      : null;

  @override
  Widget build(BuildContext context) => CommandListener(
    command: viewModel.pick,
    onError: widget.onError,
    child: CommandListener(
      command: viewModel.import,
      onOk: _onImported,
      onError: widget.onError,
      child: CommandListener(
        command: viewModel.restoreDeleted,
        onError: widget.onError,
        child: ListenableBuilder(
          listenable: Listenable.merge([
            viewModel,
            viewModel.pick,
            viewModel.import,
            viewModel.restoreDeleted,
          ]),
          builder: (context, _) => PopScope(
            canPop: !isRunning,
            child: widget.builder(context, this),
          ),
        ),
      ),
    ),
  );
}
