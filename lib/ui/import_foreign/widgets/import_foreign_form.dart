import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../domain/models/import_foreign/foreign_app.dart';
import '../../../l10n/l10n.dart';
import '../../core/ui/command_listener.dart';
import '../view_models/import_foreign_viewmodel.dart';
import 'export_steps.dart';
import 'import_foreign_text.dart';

/// What the platforms have in common when another app's export is imported.
/// The page goes from the list of apps to the result. [builder] draws the
/// platform's look.
class ImportForeignForm extends StatefulWidget {
  const ImportForeignForm({
    super.key,
    required this.viewModel,
    required this.onOpenFolder,
    required this.onError,
    required this.builder,
  });

  final ImportForeignViewModel viewModel;

  /// Shows the folder with this id in the vault.
  final void Function(String id) onOpenFolder;
  final void Function(BuildContext context, Exception error) onError;
  final Widget Function(BuildContext context, ImportForeignFormState form)
  builder;

  @override
  State<ImportForeignForm> createState() => ImportForeignFormState();
}

class ImportForeignFormState extends State<ImportForeignForm> {
  final password = TextEditingController();
  final passwordFocus = FocusNode();
  ForeignImportStep? _shownStep;

  ImportForeignViewModel get viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    viewModel.addListener(_onChange);
  }

  @override
  void dispose() {
    viewModel.removeListener(_onChange);
    password.dispose();
    passwordFocus.dispose();
    super.dispose();
  }

  /// Another file has its own password.
  void _onChange() {
    if (viewModel.step == _shownStep) return;
    _shownStep = viewModel.step;
    if (_shownStep == ForeignImportStep.instructions) password.clear();
  }

  ForeignApp get _app => viewModel.app!;

  /// The app's name in a sentence.
  String get appName => viewModel.preview?.sender ?? _app.label(context.l10n);

  bool get isCsv => _app == ForeignApp.generic;

  /// Null while something runs.
  VoidCallback? get pick =>
      viewModel.isBusy ? null : () => unawaited(viewModel.pick.execute());

  VoidCallback? get receive =>
      viewModel.isBusy ? null : () => unawaited(viewModel.receive.execute());

  VoidCallback? get openFile => viewModel.isBusy || !viewModel.canOpenFile
      ? null
      : () => unawaited(_openFile());

  VoidCallback? get applyColumns => viewModel.isBusy
      ? null
      : () => unawaited(viewModel.applyColumns.execute());

  VoidCallback? get import => viewModel.isBusy || !viewModel.canImport
      ? null
      : () => unawaited(viewModel.import.execute());

  VoidCallback? get deleteExport => viewModel.isBusy
      ? null
      : () => unawaited(viewModel.deleteExport.execute());

  /// Only once the import is done.
  void openFolder() => widget.onOpenFolder(viewModel.result!.folderId);

  Future<void> _openFile() async {
    await viewModel.openFile.execute();
    if (!mounted || !viewModel.isPasswordWrong) return;
    passwordFocus.requestFocus();
  }

  bool get _canReceive => viewModel.transfer.isAvailable;

  ExportWay get exportWay => viewModel.usesFile
      ? ExportWay.file
      : exportWayFor(_app, canReceive: _canReceive);

  String get exportTitle {
    final l10n = context.l10n;
    final name = _app.label(l10n);
    if (isCsv) return l10n.foreignImportExportTitleCsv;
    if (_app == ForeignApp.apple) {
      return _isDesktop ? l10n.foreignImportImportTitle(name) : name;
    }
    return exportWay == ExportWay.requested
        ? name
        : l10n.foreignImportExportTitle(name);
  }

  String get exportIn {
    final l10n = context.l10n;
    return switch (_app) {
      ForeignApp.generic => l10n.foreignImportExportInCsv,
      ForeignApp.safari when _platform == TargetPlatform.iOS =>
        l10n.foreignImportExportInSafariIos,
      ForeignApp.apple when _platform == TargetPlatform.android =>
        l10n.foreignImportExportInComputer,
      ForeignApp.apple when exportWay == ExportWay.sentOrFile =>
        l10n.foreignImportWithFile,
      _ => l10n.foreignImportExportIn(_app.label(l10n)),
    };
  }

  String get directIn => _platform == TargetPlatform.iOS
      ? context.l10n.foreignImportExportIn(_app.label(context.l10n))
      : context.l10n.foreignImportDirect;

  List<ExportStep> get exportSteps =>
      exportStepsFor(context.l10n, _app, canReceive: _canReceive);

  List<ExportStep> get directSteps => directStepsFor(context.l10n, _app);

  String get privacyNote => switch (_app) {
    ForeignApp.safari => context.l10n.foreignImportPrivacyNoteSafari,
    ForeignApp.apple when _platform == TargetPlatform.android =>
      context.l10n.foreignImportPrivacyNoteApple,
    _ => context.l10n.foreignImportPrivacyNote,
  };

  /// Null if there is nothing to add.
  String? get exportHint =>
      _app == ForeignApp.apple && _platform == TargetPlatform.android
      ? context.l10n.foreignImportOnlyIphone
      : null;

  String get outdatedText => context.l10n.foreignImportAppleOutdated(
    viewModel.transfer.systemVersion,
  );

  void importFromSafari() => viewModel.chooseApp(ForeignApp.safari);

  static TargetPlatform get _platform => defaultTargetPlatform;

  static bool get _isDesktop =>
      _platform != TargetPlatform.android && _platform != TargetPlatform.iOS;

  String get plainTextWarning => _app == ForeignApp.bitwarden
      ? context.l10n.foreignImportMaybePlainWarning
      : context.l10n.foreignImportPlainWarning;

  String? get problem {
    final l10n = context.l10n;
    return switch (viewModel.problem) {
      null => null,
      ExportProblem.wrongFormat =>
        isCsv
            ? l10n.foreignImportFileWrongCsv
            : l10n.foreignImportFileWrong(appName),
      ExportProblem.restricted => l10n.foreignImportFileRestricted,
      ExportProblem.tooLarge => l10n.foreignImportFileTooLarge,
      ExportProblem.changed => l10n.foreignImportFileChanged,
      ExportProblem.unreadable => l10n.foreignImportFileUnreadable,
      ExportProblem.noSender => l10n.foreignImportNoSender,
      ExportProblem.notReceived => l10n.foreignImportNotReceived,
      ExportProblem.receivedWrongFormat => l10n.foreignImportReceivedWrong,
      ExportProblem.receivedTooLarge => l10n.foreignImportReceivedTooLarge,
    };
  }

  String get fileName => viewModel.isReceived ? appName : viewModel.fileName;

  String get fileDetails {
    final l10n = context.l10n;
    if (viewModel.isReceived) return l10n.foreignImportReceived;
    final preview = viewModel.preview!;
    if (isCsv) {
      return [
        l10n.foreignImportColumnCount(preview.columns.length),
        l10n.foreignImportRowCount(viewModel.rowCount),
      ].join(' · ');
    }
    return preview.passwordProtected
        ? l10n.foreignImportFromProtected(appName)
        : l10n.foreignImportFrom(appName);
  }

  String? get passwordError => viewModel.isPasswordWrong
      ? context.l10n.foreignImportPasswordWrong(appName)
      : null;

  String columnName(int index) {
    final name = viewModel.preview!.columns[index].name.trim();
    return name.isEmpty
        ? context.l10n.foreignImportColumnUnnamed(index + 1)
        : name;
  }

  String get nothingText => viewModel.isReceived
      ? context.l10n.foreignImportNothingReceived
      : context.l10n.foreignImportNothing;

  String? get passkeyNote => viewModel.preview!.notImported.passkeys == 0
      ? null
      : viewModel.isReceived
      ? context.l10n.foreignImportPasskeyUnreadable(appName)
      : context.l10n.foreignImportPasskeyNote(appName);

  String? get totpNote {
    final count = viewModel.preview!.warningCount;
    return count > 0 ? context.l10n.foreignImportTotpNote(count) : null;
  }

  String get doneText => context.l10n.foreignImportDoneText(
    viewModel.result!.added,
    viewModel.result!.folderName,
  );

  String get keptText => context.l10n.foreignImportKept(appName);

  String get deleteWarning => viewModel.preview!.passwordProtected
      ? context.l10n.foreignImportDeleteWarningProtected
      : context.l10n.foreignImportDeleteWarning;

  @override
  Widget build(BuildContext context) => viewModel.commands.fold(
    ListenableBuilder(
      listenable: Listenable.merge([viewModel, ...viewModel.commands]),
      builder: (context, _) => PopScope(
        canPop:
            !viewModel.canGoBack &&
            viewModel.step != ForeignImportStep.importing,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) viewModel.back();
        },
        child: KeyedSubtree(
          // Each step starts at its top.
          key: ValueKey(viewModel.step),
          child: widget.builder(context, this),
        ),
      ),
    ),
    (child, command) => CommandListener<void>(
      command: command,
      onError: widget.onError,
      child: child,
    ),
  );
}
