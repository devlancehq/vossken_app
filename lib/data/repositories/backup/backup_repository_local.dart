import 'dart:async';
import 'dart:typed_data';

import 'package:vossken_core/vossken_core.dart' show DeletedRecordsAction;
import 'package:vossken_files/vossken_files.dart';

import '../../../domain/errors.dart';
import '../../../domain/models/backup/backup_info.dart';
import '../../../domain/models/backup/export_outcome.dart';
import '../../../domain/models/backup/import_mode.dart';
import '../../../domain/models/backup/import_progress.dart';
import '../../../domain/models/backup/import_result.dart';
import '../../../domain/models/backup/picked_backup.dart';
import '../../../domain/models/vault/vault_state.dart';
import '../../../utils/bytes.dart';
import '../../../utils/result.dart';
import '../../services/file_service.dart';
import '../../services/vault_path_service.dart';
import '../../services/vault_session.dart';
import 'backup_mapper.dart';
import 'backup_repository.dart';

class BackupRepositoryLocal implements BackupRepository {
  BackupRepositoryLocal({
    required this._session,
    required this._files,
    required this._fileService,
    required this._vaultPathService,
    this._now = DateTime.now,
  }) : _wasUnlocked = _session.isUnlocked {
    _session.addListener(_onSession);
  }

  static const exportFolder = 'vossken-export';
  static const importFolder = 'vossken-import';

  /// Keeps a wrong pick from filling the device.
  static const maxBackupBytes = 256 * 1024 * 1024;

  final VaultSession _session;
  final VosskenFiles _files;
  final FileService _fileService;
  final VaultPathService _vaultPathService;
  final DateTime Function() _now;

  bool _wasUnlocked;

  /// The folder of the current pick. Each pick gets its own, so a cancelled
  /// one leaves the file before it alone.
  String? _pickedFolder;
  var _picks = 0;

  @override
  Future<Result<ExportOutcome>> export() async {
    try {
      final String folder;
      switch (await _createFolder(exportFolder)) {
        case Ok(:final value):
          folder = value;
        case Error(:final error):
          return Result.error(error);
      }
      final name = _backupName(_now());
      final path = '$folder/$name';
      final exported = await _session.runUnlocked(
        (core, vault) async =>
            exportResultFromCore(await core.export(vault, path)),
      );
      switch (exported) {
        case Error(:final error):
          return Result.error(error);
        case Ok(:final value):
          final saved = await _files.saveCopy(
            sourcePath: path,
            suggestedName: name,
          );
          return Result.ok(
            saved
                ? ExportOutcome.saved(value)
                : const ExportOutcome.cancelled(),
          );
      }
    } on FilesException catch (e) {
      return Result.error(_fileError(e));
    } finally {
      await _deleteFolder(exportFolder);
    }
  }

  @override
  Future<Result<PickedBackup?>> pick() async {
    final startedUnlocked = _session.isUnlocked;
    final name = '$importFolder/${++_picks}';
    String? path;
    try {
      switch (await _createFolder(name)) {
        case Error(:final error):
          return Result.error(error);
        case Ok(value: final folder):
          final picked = await _files.pickCopy(
            destinationDirectory: folder,
            maxBytes: maxBackupBytes,
          );
          if (startedUnlocked && !_session.isUnlocked) {
            return const Result.error(
              VosskenException(VosskenError.locked, 'The vault is locked'),
            );
          }
          if (picked == null) return const Result.ok(null);
          path = picked.path;
          final earlier = _pickedFolder;
          _pickedFolder = name;
          if (earlier != null) await _deleteFolder(earlier);
          return Result.ok(PickedBackup(path: path, name: picked.name));
      }
    } on FilesException catch (e) {
      return Result.error(_fileError(e));
    } finally {
      if (path == null) {
        await _deleteFolder(_pickedFolder == null ? importFolder : name);
      }
    }
  }

  @override
  Future<Result<void>> discardPicked() {
    _pickedFolder = null;
    return _deleteFolder(importFolder);
  }

  @override
  Future<Result<BackupInfo>> info(String backupPath) async {
    final result = _session.state == VaultState.none
        ? await _session.runWithoutVault(
            (core) async =>
                backupInfoFromCore(await core.backupInfo(null, backupPath)),
          )
        : await _session.runUnlocked(
            (core, vault) async =>
                backupInfoFromCore(await core.backupInfo(vault, backupPath)),
          );
    if (result is Error<BackupInfo>) await discardPicked();
    return result;
  }

  @override
  Future<Result<ImportResult>> import(
    String backupPath,
    Uint8List password,
    Uint8List secretKey,
    ImportMode mode,
  ) async {
    try {
      final result = await _session.runUnlocked(
        (core, vault) async => importResultFromCore(
          await core.import(
            vault,
            backupPath,
            password,
            secretKey,
            importModeToCore(mode),
          ),
        ),
        writes: true,
      );
      await _discardUnlessRetryable(result);
      return result;
    } finally {
      wipe(password);
      wipe(secretKey);
    }
  }

  @override
  Future<Result<ImportProgress>> importProgress() => _session.runUnlocked(
    (core, vault) async =>
        importProgressFromCore(await core.importProgress(vault)),
  );

  @override
  Future<Result<ImportResult>> restoreDeleted() => _session.runUnlocked(
    (core, vault) async => importResultFromCore(
      await core.importRestoreDeleted(vault, DeletedRecordsAction.restore),
    ),
    writes: true,
  );

  @override
  Future<Result<void>> discardDeleted() => _session.runUnlocked(
    (core, vault) =>
        core.importRestoreDeleted(vault, DeletedRecordsAction.discard),
  );

  @override
  Future<Result<ImportResult>> restore(
    String backupPath,
    Uint8List password,
    Uint8List secretKey,
  ) async {
    try {
      final result = await _restore(backupPath, password, secretKey);
      await _discardUnlessRetryable(result);
      return result;
    } finally {
      wipe(password);
      wipe(secretKey);
    }
  }

  Future<Result<ImportResult>> _restore(
    String backupPath,
    Uint8List password,
    Uint8List secretKey,
  ) async {
    if (_session.state case VaultState.locked || VaultState.unlocked) {
      return const Result.error(
        VosskenException(VosskenError.conflict, 'There is already a vault'),
      );
    }
    switch (await _vaultPathService.vaultFilePath()) {
      case Error(:final error):
        return Result.error(error);
      case Ok(value: final vaultPath):
        return _session.runWithoutVault((core) async {
          final restored = await core.restore(
            vaultPath,
            backupPath,
            password,
            secretKey,
          );
          await _session.attach(restored.handle, unlocked: true);
          return importResultFromCore(restored.result);
        });
    }
  }

  @override
  Future<Result<void>> deleteTemporaryFiles() async {
    final exports = await _deleteFolder(exportFolder);
    final imports = await _deleteFolder(importFolder);
    return exports is Error<void> ? exports : imports;
  }

  @override
  void dispose() => _session.removeListener(_onSession);

  void _onSession() {
    final unlocked = _session.isUnlocked;
    if (_wasUnlocked && !unlocked) unawaited(discardPicked());
    _wasUnlocked = unlocked;
  }

  /// A mistyped password or Secret Key keeps the copy for another try.
  Future<void> _discardUnlessRetryable(Result<ImportResult> result) async {
    if (result case Error(
      error: VosskenException(
        error: VosskenError.wrongPassword || VosskenError.invalidArgument,
      ),
    )) {
      return;
    }
    await discardPicked();
  }

  /// Creates [name] empty and returns its path.
  Future<Result<String>> _createFolder(String name) async {
    final deleted = await _deleteFolder(name);
    if (deleted case Error(:final error)) return Result.error(error);
    switch (await _vaultPathService.cacheDirectory()) {
      case Error(:final error):
        return Result.error(error);
      case Ok(:final value):
        final path = '$value/$name';
        return switch (await _fileService.createDirectory(path)) {
          Ok() => Result.ok(path),
          Error() => const Result.error(_storageUnavailable),
        };
    }
  }

  Future<Result<void>> _deleteFolder(String name) async {
    switch (await _vaultPathService.cacheDirectory()) {
      case Error(:final error):
        return Result.error(error);
      case Ok(:final value):
        return switch (await _fileService.deleteDirectory('$value/$name')) {
          Ok() => const Result.ok(null),
          Error() => const Result.error(_storageUnavailable),
        };
    }
  }

  static const _storageUnavailable = AppException(AppError.storageUnavailable);

  /// Only the date: the user may share the file.
  static String _backupName(DateTime day) {
    final date = day.toIso8601String().substring(0, 10);
    return 'vossken-backup-$date.vossken';
  }

  static AppException _fileError(FilesException e) => AppException(
    switch (e.code) {
      FilesErrorCode.unavailable ||
      FilesErrorCode.busy => AppError.filePickerUnavailable,
      FilesErrorCode.tooLarge => AppError.fileTooLarge,
      FilesErrorCode.failed => AppError.fileFailed,
    },
  );
}
