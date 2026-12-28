import 'dart:typed_data';

import '../../../domain/models/backup/backup_info.dart';
import '../../../domain/models/backup/export_outcome.dart';
import '../../../domain/models/backup/import_mode.dart';
import '../../../domain/models/backup/import_progress.dart';
import '../../../domain/models/backup/import_result.dart';
import '../../../domain/models/backup/picked_backup.dart';
import '../../../utils/result.dart';

/// Backup files on their way out of and into the app.
///
/// The core reads and writes real paths only, so both ways go through a
/// private folder in the app's cache. A folder is deleted as soon as its flow
/// ends, and [deleteTemporaryFiles] removes what a killed app left behind.
///
/// Every [Uint8List] is a secret and zeroed when the call ends.
abstract class BackupRepository {
  /// Backs up the unlocked vault and lets the user choose where to save it.
  Future<Result<ExportOutcome>> export();

  /// Lets the user pick a backup and returns a private copy of it, or null
  /// if they cancelled. A new copy replaces the one before it, but
  /// cancelling keeps that one.
  ///
  /// The copy is deleted after a successful [import] or [restore], when the
  /// vault locks, and after any failure except a wrong password or Secret
  /// Key, which can be tried again. Call [discardPicked] when the user leaves
  /// earlier.
  Future<Result<PickedBackup?>> pick();

  Future<Result<void>> discardPicked();

  /// Works with an unlocked vault, or without any.
  Future<Result<BackupInfo>> info(String backupPath);

  /// Imports into the unlocked vault. [password] and [secretKey] are the
  /// backup's own. Slow: see [importProgress].
  Future<Result<ImportResult>> import(
    String backupPath,
    Uint8List password,
    Uint8List secretKey,
    ImportMode mode,
  );

  /// Where a running [import] is.
  Future<Result<ImportProgress>> importProgress();

  /// Brings back the records that the last merge left deleted.
  Future<Result<ImportResult>> restoreDeleted();

  /// Forgets the records that [restoreDeleted] could bring back.
  Future<Result<void>> discardDeleted();

  /// Creates this device's vault from a backup and leaves it unlocked. Slow.
  Future<Result<ImportResult>> restore(
    String backupPath,
    Uint8List password,
    Uint8List secretKey,
  );

  /// Call once at app start.
  Future<Result<void>> deleteTemporaryFiles();

  void dispose();
}
