import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/auto_lock/auto_lock_repository.dart';
import '../../../data/repositories/import_foreign/import_foreign_repository.dart';
import '../../../domain/errors.dart';
import '../../../domain/models/import_foreign/column_choice.dart';
import '../../../domain/models/import_foreign/column_kind.dart';
import '../../../domain/models/import_foreign/direct_transfer.dart';
import '../../../domain/models/import_foreign/foreign_app.dart';
import '../../../domain/models/import_foreign/foreign_import_result.dart';
import '../../../domain/models/import_foreign/foreign_preview.dart';
import '../../../domain/models/import_foreign/picked_export.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

enum ForeignImportStep {
  apps,
  instructions,
  password,
  columns,
  check,
  importing,
  done,
}

/// Why the picked file or the received data can't be imported.
enum ExportProblem {
  wrongFormat,

  /// Only the account that exported it can open it.
  restricted,
  tooLarge,
  changed,
  unreadable,

  /// No app on this device can send its passwords.
  noSender,
  notReceived,
  receivedWrongFormat,
  receivedTooLarge,
}

/// What an import counts.
enum ForeignCount {
  logins,
  cards,
  notes,
  keys,
  folders,
  passkeys,
  attachments,
  identities,
  other,
  badRows,
  added,
  foldersAdded,
  notImported,
  passkeysLeft,
  attachmentsLeft,
}

/// Imports another app's export into a new folder of the open vault.
class ImportForeignViewModel extends ChangeNotifier {
  ImportForeignViewModel({
    required this._importForeignRepository,
    required this._autoLockRepository,
  }) {
    pick = Command0(_pick);
    receive = Command0(_receive);
    openFile = Command0(_openFile);
    applyColumns = Command0(_applyColumns);
    import = Command0(_import);
    deleteExport = Command0(_deleteExport);
    // An offer that comes while something runs waits until it ends.
    for (final command in commands) {
      if (command != receive) command.addListener(_onOffer);
    }
    _importForeignRepository.addListener(_onOffer);
    unawaited(_loadTransfer());
    // Not while the page is being built.
    scheduleMicrotask(_onOffer);
  }

  static const _activityInterval = Duration(seconds: 5);

  final ImportForeignRepository _importForeignRepository;
  final AutoLockRepository _autoLockRepository;

  /// Runs until the picked file is checked.
  late final Command0<void> pick;

  /// Takes another app's passwords without a file. Runs until they are
  /// checked.
  late final Command0<void> receive;

  /// Opens a protected file with the password.
  late final Command0<void> openFile;

  /// Checks the file again with the user's columns.
  late final Command0<void> applyColumns;

  /// Slow.
  late final Command0<void> import;

  late final Command0<void> deleteExport;

  late final List<Command<void>> commands = [
    pick,
    receive,
    openFile,
    applyColumns,
    import,
    deleteExport,
  ];

  bool _disposed = false;
  ForeignImportStep _step = ForeignImportStep.apps;
  ForeignApp? _app;
  DirectTransfer _transfer = const DirectTransfer();
  bool _usesFile = false;
  PickedExport? _export;
  ForeignPreview? _preview;
  DateTime _day = DateTime.now();
  String _password = '';
  bool _obscurePassword = true;
  bool _isPasswordWrong = false;
  List<ColumnChoice> _columns = const [];
  ExportProblem? _problem;
  ForeignImportResult? _result;
  bool _isDeleted = false;
  bool _isDeleteRefused = false;

  ForeignImportStep get step =>
      import.running ? ForeignImportStep.importing : _step;

  /// Null until the user picks one.
  ForeignApp? get app => _app;

  /// Whether other apps can send their passwords straight to this one.
  DirectTransfer get transfer => _transfer;

  /// The user wants a file although the app could send its passwords.
  bool get usesFile => _usesFile;

  /// The export was sent by the other app, so there is no file.
  bool get isReceived => _export?.isReceived ?? false;

  String get fileName => _export?.name ?? '';

  /// Null until a usable file is picked.
  ForeignPreview? get preview => _preview;

  bool get obscurePassword => _obscurePassword;

  bool get isPasswordWrong => _isPasswordWrong;

  bool get canOpenFile => _password.isNotEmpty;

  /// What each column of a CSV file becomes. Can't be modified.
  List<ColumnChoice> get columns => _columns;

  ExportProblem? get problem => _problem;

  bool get isBusy => commands.any((command) => command.running);

  bool get canImport => (_preview?.counts.items ?? 0) > 0;

  /// How many rows a CSV file has, without its header. Only with a [preview].
  int get rowCount => _preview!.counts.items + _preview!.skippedCount;

  /// What the import would add. Only with a [preview].
  List<(ForeignCount, int)> get willAdd {
    final counts = _preview!.counts;
    return _present([
      (ForeignCount.logins, counts.logins),
      (ForeignCount.passkeys, counts.passkeys),
      (ForeignCount.cards, counts.cards),
      (ForeignCount.notes, counts.notes),
      (ForeignCount.keys, counts.privateKeys),
      (ForeignCount.folders, counts.folders),
    ]);
  }

  /// What the import would leave out. Only with a [preview].
  List<(ForeignCount, int)> get wontAdd {
    final preview = _preview!;
    final left = preview.notImported;
    return _present([
      (ForeignCount.passkeys, left.passkeys),
      (ForeignCount.attachments, left.attachments),
      (ForeignCount.identities, left.identities),
      (ForeignCount.other, left.other),
      // The skipped entries hold the identities and others too.
      (
        ForeignCount.badRows,
        preview.skippedCount - left.identities - left.other,
      ),
    ]);
  }

  /// What the import did. Only with a [result].
  List<(ForeignCount, int)> get happened {
    final result = _result!;
    return [
      (ForeignCount.added, result.added),
      // The new folder itself counts too.
      (ForeignCount.foldersAdded, result.counts.folders + 1),
      ..._present([
        (ForeignCount.notImported, result.skippedCount),
        (ForeignCount.passkeysLeft, result.notImported.passkeys),
        (ForeignCount.attachmentsLeft, result.notImported.attachments),
      ]),
    ];
  }

  /// Null until the import is done.
  ForeignImportResult? get result => _result;

  bool get canDelete =>
      _result != null &&
      (_export?.canDelete ?? false) &&
      !_isDeleted &&
      !_isDeleteRefused;

  bool get isDeleted => _isDeleted;

  bool get isDeleteRefused => _isDeleteRefused;

  /// Whether [back] has a step to go to.
  bool get canGoBack => switch (step) {
    ForeignImportStep.apps ||
    ForeignImportStep.importing ||
    ForeignImportStep.done => false,
    _ => true,
  };

  void chooseApp(ForeignApp app) {
    _app = app;
    _usesFile = false;
    _problem = null;
    _step = ForeignImportStep.instructions;
    notifyListeners();
  }

  void useFile() {
    _usesFile = true;
    _problem = null;
    notifyListeners();
  }

  void back() {
    if (!canGoBack || isBusy) return;
    if (_step == ForeignImportStep.check && _app == ForeignApp.generic) {
      _step = ForeignImportStep.columns;
    } else if (_step == ForeignImportStep.instructions && _usesFile) {
      _usesFile = false;
      _problem = null;
    } else if (_step == ForeignImportStep.instructions) {
      _step = ForeignImportStep.apps;
      _problem = null;
    } else {
      _forgetFile();
    }
    notifyListeners();
  }

  void setPassword(String value) {
    _autoLockRepository.activity();
    if (value == _password) return;
    _password = value;
    _isPasswordWrong = false;
    notifyListeners();
  }

  void toggleObscurePassword() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  void setColumnKind(int index, ColumnKind kind) =>
      _setColumn(index, _columns[index].copyWith(kind: kind));

  void setColumnHidden(int index, bool hide) =>
      _setColumn(index, _columns[index].copyWith(hide: hide));

  void _setColumn(int index, ColumnChoice choice) {
    _columns = List.unmodifiable([..._columns]..[index] = choice);
    notifyListeners();
  }

  Future<void> _loadTransfer() async {
    final transfer = await _importForeignRepository.directTransfer();
    if (_disposed) return;
    _transfer = transfer;
    notifyListeners();
  }

  /// Another app opened this one to send its passwords.
  void _onOffer() {
    if (_disposed || isBusy || !_importForeignRepository.hasOffer) return;
    // The time without use can have run out in the other app. Then the offer
    // has to wait for the next unlock.
    _autoLockRepository.appShown();
    if (_disposed) return;
    _forgetFile();
    _app = ForeignApp.apple;
    _usesFile = false;
    _result = null;
    _isDeleted = false;
    _isDeleteRefused = false;
    notifyListeners();
    unawaited(receive.execute());
  }

  Future<Result<void>> _receive() async {
    if (_app == null) return const Result.ok(null);
    switch (await _autoLockRepository.whileSystemSheet(
      _importForeignRepository.receive,
    )) {
      case Ok(value: final export?):
        return _open(export);
      case Ok():
        return const Result.ok(null);
      case Error(:final error):
        return _disposed ? const Result.ok(null) : _onError(error);
    }
  }

  Future<Result<void>> _pick() async {
    if (_app == null) return const Result.ok(null);
    final PickedExport export;
    switch (await _autoLockRepository.whileSystemSheet(
      _importForeignRepository.pick,
    )) {
      case Ok(value: final file?):
        export = file;
      case Ok():
        return const Result.ok(null);
      case Error(:final error):
        return Result.error(error);
    }
    return _open(export);
  }

  Future<Result<void>> _open(PickedExport export) async {
    if (_disposed) return _importForeignRepository.release(export);
    // The file before is released already.
    _export = null;
    _forgetFile();
    _export = export;
    _day = DateTime.now();
    return _check(
      onOpened: (preview) {
        _columns = List.unmodifiable([
          for (final column in preview.columns)
            ColumnChoice(
              kind: column.kind ?? ColumnKind.text,
              hide: column.hide,
            ),
        ]);
        _step = preview.needsPassword
            ? ForeignImportStep.password
            : _app == ForeignApp.generic
            ? ForeignImportStep.columns
            : ForeignImportStep.check;
      },
    );
  }

  Future<Result<void>> _openFile() async {
    if (!canOpenFile) return const Result.ok(null);
    _isPasswordWrong = false;
    return _check(onOpened: (_) => _step = ForeignImportStep.check);
  }

  Future<Result<void>> _applyColumns() => _check(
    columns: _columns,
    onOpened: (_) => _step = ForeignImportStep.check,
  );

  Future<Result<void>> _check({
    List<ColumnChoice>? columns,
    required void Function(ForeignPreview preview) onOpened,
  }) async {
    final export = _export;
    if (export == null) return const Result.ok(null);
    final result = await _keepUnlocked(
      () => _importForeignRepository.preview(
        export,
        _app!,
        utf8.encode(_password),
        day: _day,
        columns: columns,
      ),
    );
    if (_disposed) return _importForeignRepository.release(export);
    switch (result) {
      case Ok(:final value):
        _preview = value;
        onOpened(value);
        return const Result.ok(null);
      case Error(:final error):
        return _onError(error);
    }
  }

  Future<Result<void>> _import() async {
    final export = _export;
    final preview = _preview;
    if (export == null || preview == null || !canImport) {
      return const Result.ok(null);
    }
    final result = await _keepUnlocked(
      () => _importForeignRepository.commit(
        export,
        _app!,
        utf8.encode(_password),
        fileSha256: preview.fileSha256,
        day: _day,
        columns: _app == ForeignApp.generic ? _columns : null,
      ),
    );
    if (_disposed) return _importForeignRepository.release(export);
    switch (result) {
      case Ok(:final value):
        _result = value;
        _password = '';
        _step = ForeignImportStep.done;
        return const Result.ok(null);
      case Error(:final error):
        return _onError(error);
    }
  }

  /// Shows what the user can correct on the page. Returns everything else.
  Result<void> _onError(Exception error) {
    final problem = switch (error) {
      AppException(error: AppError.transferNoSender) => ExportProblem.noSender,
      AppException(error: AppError.transferFailed) =>
        ExportProblem.notReceived,
      VosskenException(error: VosskenError.importFormat) when isReceived =>
        ExportProblem.receivedWrongFormat,
      VosskenException(error: VosskenError.importTooLarge) when isReceived =>
        ExportProblem.receivedTooLarge,
      VosskenException(error: VosskenError.importFormat) =>
        ExportProblem.wrongFormat,
      VosskenException(error: VosskenError.importRestricted) =>
        ExportProblem.restricted,
      VosskenException(error: VosskenError.importTooLarge) ||
      AppException(error: AppError.fileTooLarge) => ExportProblem.tooLarge,
      VosskenException(error: VosskenError.importChanged) =>
        ExportProblem.changed,
      VosskenException(error: VosskenError.ioError) ||
      AppException(error: AppError.fileFailed) => ExportProblem.unreadable,
      _ => null,
    };
    if (problem != null) {
      _forgetFile();
      _problem = problem;
    } else if (error case VosskenException(
      error: VosskenError.wrongPassword,
    )) {
      _isPasswordWrong = true;
      _step = ForeignImportStep.password;
    } else {
      // Without a preview there is no page for the file.
      if (_preview == null) _forgetFile();
      return Result.error(error);
    }
    return const Result.ok(null);
  }

  Future<Result<void>> _deleteExport() async {
    final export = _export;
    if (export == null || !canDelete) return const Result.ok(null);
    final result = await _importForeignRepository.delete(export);
    final isDeleted = result is Ok<bool> && result.value;
    _isDeleted = isDeleted;
    _isDeleteRefused = !isDeleted;
    return const Result.ok(null);
  }

  /// Waiting for [action] counts as using the app.
  Future<T> _keepUnlocked<T>(Future<T> Function() action) async {
    final timer = Timer.periodic(
      _activityInterval,
      (_) => _autoLockRepository.activity(),
    );
    try {
      return await action();
    } finally {
      timer.cancel();
    }
  }

  static List<(ForeignCount, int)> _present(
    List<(ForeignCount, int)> counts,
  ) => [
    for (final count in counts)
      if (count.$2 > 0) count,
  ];

  /// Goes back to where a file is picked.
  void _forgetFile() {
    final export = _export;
    if (export != null) unawaited(_importForeignRepository.release(export));
    _export = null;
    _preview = null;
    _password = '';
    _obscurePassword = true;
    _isPasswordWrong = false;
    _columns = const [];
    _problem = null;
    _step = ForeignImportStep.instructions;
  }

  @override
  void dispose() {
    _disposed = true;
    _importForeignRepository.removeListener(_onOffer);
    final export = _export;
    // A running command releases the file when it ends.
    if (export != null &&
        !pick.running &&
        !receive.running &&
        !openFile.running &&
        !applyColumns.running &&
        !import.running) {
      unawaited(_importForeignRepository.release(export));
    }
    _password = '';
    for (final command in commands) {
      command.dispose();
    }
    super.dispose();
  }
}
