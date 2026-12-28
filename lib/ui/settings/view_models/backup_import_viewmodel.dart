import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/auto_lock/auto_lock_repository.dart';
import '../../../data/repositories/backup/backup_repository.dart';
import '../../../domain/errors.dart';
import '../../../domain/models/backup/backup_info.dart';
import '../../../domain/models/backup/import_mode.dart';
import '../../../domain/models/backup/import_progress.dart';
import '../../../domain/models/backup/import_result.dart';
import '../../../domain/models/backup/picked_backup.dart';
import '../../../domain/use_cases/backup/backup_import_use_case.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

enum ImportProblem {
  /// Not a backup, or one from a newer version.
  unusableFile,
  damagedFile,

  /// There is no telling whether the password or the Secret Key is wrong.
  wrongKeys,

  /// The Secret Key has a typo.
  invalidSecretKey,
}

/// What an import did to the items and folders.
enum ImportChange {
  removed,
  restored,
  added,
  updated,
  conflicts,
  newer,
  unchanged,
  broughtBack,
}

/// Why an entry of the backup was left out.
enum ImportWarning { unreadable, damagedHere, unsupported, notBroughtBack }

/// Imports a backup file into the open vault.
class BackupImportViewModel extends ChangeNotifier {
  BackupImportViewModel({
    required this._backupRepository,
    required this._backupImportUseCase,
    required this._autoLockRepository,
  }) {
    pick = Command0(_pick);
    import = Command0(_import);
    restoreDeleted = Command0(_restoreDeleted);
  }

  static const _progressInterval = Duration(milliseconds: 200);

  final BackupRepository _backupRepository;
  final BackupImportUseCase _backupImportUseCase;
  final AutoLockRepository _autoLockRepository;

  /// Runs until the system's file picker is closed.
  late final Command0<void> pick;

  /// Slow. The value is false if the user has to correct something, see
  /// [problem].
  late final Command0<bool> import;

  /// Brings back what the import left deleted.
  late final Command0<void> restoreDeleted;

  bool _disposed = false;
  PickedBackup? _file;
  BackupInfo? _info;
  String _password = '';
  String _secretKey = '';
  bool _obscurePassword = true;
  bool _isOwnKeyUnusable = false;
  ImportMode _mode = ImportMode.merge;
  ImportProblem? _problem;
  ImportProgress _progress = ImportProgress.idle;
  ImportResult? _result;
  ImportResult? _broughtBack;

  /// Null until a usable backup is picked.
  BackupInfo? get info => _info;

  /// The name of the picked file, without its ending.
  String get fileName {
    final name = _file?.name ?? '';
    final dot = name.lastIndexOf('.');
    return dot > 0 ? name.substring(0, dot) : name;
  }

  bool get obscurePassword => _obscurePassword;

  /// This device's own Secret Key opens the backups of its vault.
  bool get needsSecretKey =>
      _info != null && (!_info!.sameVault || _isOwnKeyUnusable);

  ImportMode get mode => _mode;

  ImportProblem? get problem => _problem;

  bool get canImport =>
      _info != null &&
      _password.isNotEmpty &&
      (!needsSecretKey || _secretKey.isNotEmpty);

  /// Of the running import.
  ImportProgress get progress => _progress;

  /// From 0 to 1, or null while there is nothing to count.
  double? get progressValue =>
      _progress.step == ImportStep.checking && _progress.total > 0
      ? _progress.done / _progress.total
      : null;

  /// Null until the import is done.
  ImportResult? get result => _result;

  /// Null until [restoreDeleted] is done.
  ImportResult? get broughtBack => _broughtBack;

  bool get canRestoreDeleted =>
      _broughtBack == null && (_result?.deletedHere ?? 0) > 0;

  /// Whether the vault already had everything. Only with a [result].
  bool get wasUpToDate {
    final result = _result!;
    return result.added + result.updated + result.deleted + result.conflicts ==
            0 &&
        result.skipped + result.deletedHere + result.keptNewer == 0;
  }

  /// With how many items and folders. Only with a [result].
  List<(ImportChange, int)> get changes {
    final result = _result!;
    return _present([
      if (_mode == ImportMode.replace) ...[
        (ImportChange.removed, result.deleted),
        (ImportChange.restored, result.added + result.updated),
      ] else ...[
        (ImportChange.added, result.added),
        (ImportChange.updated, result.updated),
        (ImportChange.removed, result.deleted),
        (ImportChange.conflicts, result.conflicts),
        (ImportChange.newer, result.keptNewer),
        (ImportChange.unchanged, result.unchanged),
        (ImportChange.broughtBack, _broughtBack?.added ?? 0),
      ],
    ]);
  }

  /// With how many entries. Only with a [result].
  List<(ImportWarning, int)> get warnings {
    final result = _result!;
    return _present([
      (ImportWarning.unreadable, result.skippedUnreadable),
      (ImportWarning.damagedHere, result.skippedDamagedHere),
      (ImportWarning.unsupported, result.skippedUnsupported),
      (ImportWarning.notBroughtBack, _broughtBack?.skipped ?? 0),
    ]);
  }

  static List<(T, int)> _present<T>(List<(T, int)> counts) => [
    for (final count in counts)
      if (count.$2 > 0) count,
  ];

  void setPassword(String value) {
    _autoLockRepository.activity();
    if (value == _password) return;
    _password = value;
    _problem = null;
    notifyListeners();
  }

  void setSecretKey(String value) {
    _autoLockRepository.activity();
    final trimmed = value.trim();
    if (trimmed == _secretKey) return;
    _secretKey = trimmed;
    _problem = null;
    notifyListeners();
  }

  void setMode(ImportMode mode) {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
  }

  void toggleObscurePassword() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  Future<Result<void>> _pick() async {
    switch (await _autoLockRepository.whileSystemSheet(
      _backupRepository.pick,
    )) {
      case Ok(value: final file?):
        final info = await _backupRepository.info(file.path);
        if (_disposed) {
          await _backupRepository.discardPicked();
          return const Result.ok(null);
        }
        _forgetFile();
        switch (info) {
          case Ok(:final value):
            _file = file;
            _info = value;
            notifyListeners();
          case Error(
            error: VosskenException(
              error: VosskenError.invalidArgument || VosskenError.tampered,
            ),
          ):
            _problem = ImportProblem.unusableFile;
          case Error(:final error):
            return Result.error(error);
        }
      case Ok():
        break;
      case Error(error: AppException(error: AppError.fileTooLarge)):
        // No backup is that large. The file before it is still there.
        if (_info == null) {
          _problem = ImportProblem.unusableFile;
        } else {
          return const Result.error(AppException(AppError.fileTooLarge));
        }
      case Error(:final error):
        return Result.error(error);
    }
    return const Result.ok(null);
  }

  Future<Result<bool>> _import() async {
    final file = _file;
    if (file == null || !canImport) return const Result.ok(false);
    _problem = null;
    _progress = ImportProgress.idle;
    final timer = Timer.periodic(
      _progressInterval,
      (_) => unawaited(_loadProgress()),
    );
    final Result<ImportResult> result;
    try {
      result = await _backupImportUseCase.import(
        file.path,
        utf8.encode(_password),
        mode: _mode,
        secretKey: needsSecretKey ? utf8.encode(_secretKey) : null,
      );
    } finally {
      timer.cancel();
    }
    if (_disposed) {
      await _backupRepository.discardPicked();
      await _backupRepository.discardDeleted();
      return const Result.ok(false);
    }
    switch (result) {
      case Ok(:final value):
        _forgetFile();
        _result = value;
        return const Result.ok(true);
      case Error(error: VosskenException(error: VosskenError.wrongPassword)):
        _problem = ImportProblem.wrongKeys;
      case Error(error: VosskenException(error: VosskenError.invalidArgument))
          when needsSecretKey:
        _problem = ImportProblem.invalidSecretKey;
      case Error(
        error: AppException(
          error: AppError.secretKeyMissing || AppError.secretKeyUnusable,
        ),
      ):
        _isOwnKeyUnusable = true;
      case Error(error: VosskenException(error: VosskenError.tampered)):
        _forgetFile();
        _problem = ImportProblem.damagedFile;
      case Error(error: final AppException error):
        // The import didn't start, so the file is still there.
        return Result.error(error);
      case Error(:final error):
        _forgetFile();
        return Result.error(error);
    }
    return const Result.ok(false);
  }

  Future<void> _loadProgress() async {
    // Waiting for the import counts as using the app.
    _autoLockRepository.activity();
    final result = await _backupRepository.importProgress();
    if (_disposed || !import.running) return;
    if (result case Ok(:final value)
        when value.step != ImportStep.idle && value != _progress) {
      _progress = value;
      notifyListeners();
    }
  }

  Future<Result<void>> _restoreDeleted() async {
    switch (await _backupRepository.restoreDeleted()) {
      case Ok(:final value):
        _broughtBack = value;
        return const Result.ok(null);
      case Error(:final error):
        return Result.error(error);
    }
  }

  void _forgetFile() {
    _file = null;
    _info = null;
    _password = _secretKey = '';
    _isOwnKeyUnusable = false;
    _problem = null;
  }

  @override
  void dispose() {
    _disposed = true;
    // A running import cleans up when it ends.
    if (!import.running) {
      if (_file != null) unawaited(_backupRepository.discardPicked());
      if (canRestoreDeleted && !restoreDeleted.running) {
        unawaited(_backupRepository.discardDeleted());
      }
    }
    _password = _secretKey = '';
    pick.dispose();
    import.dispose();
    restoreDeleted.dispose();
    super.dispose();
  }
}
