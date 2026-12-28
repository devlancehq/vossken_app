import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/backup/backup_repository.dart';
import 'package:vossken_app/domain/models/backup/backup_info.dart';
import 'package:vossken_app/domain/models/backup/export_outcome.dart';
import 'package:vossken_app/domain/models/backup/import_mode.dart';
import 'package:vossken_app/domain/models/backup/import_progress.dart';
import 'package:vossken_app/domain/models/backup/import_result.dart';
import 'package:vossken_app/domain/models/backup/picked_backup.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/utils/bytes.dart';
import 'package:vossken_app/utils/result.dart';

import 'session_repository_fake.dart';

class BackupRepositoryFake extends Fake implements BackupRepository {
  BackupRepositoryFake(this._session, {List<String>? log}) : log = log ?? [];

  final SessionRepositoryFake _session;
  final List<String> log;
  static const result = ImportResult(
    added: 1,
    updated: 0,
    deleted: 0,
    conflicts: 0,
    skipped: 0,
    skippedIds: [],
  );
  List<int>? importedWith;
  ImportMode? importedMode;

  /// What the next picks, imports and so on end with.
  Result<PickedBackup?> picked = const Result.ok(
    PickedBackup(path: '/tmp/copy', name: 'vossken-backup.vossken'),
  );
  Result<BackupInfo> infoResult = Result.ok(
    BackupInfo(
      exportedAt: DateTime.utc(2026, 11, 12, 12),
      sameVault: true,
      bytes: 48000,
    ),
  );
  Result<ImportResult> imported = const Result.ok(result);
  Result<ImportResult> restored = const Result.ok(result);
  Result<ImportResult> broughtBack = const Result.ok(result);
  ImportProgress progress = ImportProgress.idle;

  /// Holds imports back until it completes.
  Completer<void>? importGate;

  /// Holds restores back until it completes. The vault is there before.
  Completer<void>? restoreGate;

  @override
  Future<Result<PickedBackup?>> pick() async {
    log.add('pick');
    return picked;
  }

  @override
  Future<Result<BackupInfo>> info(String backupPath) async => infoResult;

  @override
  Future<Result<void>> discardPicked() async {
    log.add('discardPicked');
    return const Result.ok(null);
  }

  @override
  Future<Result<ImportProgress>> importProgress() async => Result.ok(progress);

  @override
  Future<Result<ImportResult>> restoreDeleted() async {
    log.add('restoreDeleted');
    return broughtBack;
  }

  @override
  Future<Result<void>> discardDeleted() async {
    log.add('discardDeleted');
    return const Result.ok(null);
  }

  /// What the next exports end with.
  Result<ExportOutcome> exported = const Result.ok(ExportOutcome.cancelled());

  @override
  Future<Result<ExportOutcome>> export() async {
    log.add('export');
    return exported;
  }

  @override
  Future<Result<ImportResult>> import(
    String backupPath,
    Uint8List password,
    Uint8List secretKey,
    ImportMode mode,
  ) async {
    log.add('import');
    importedWith = [...secretKey];
    importedMode = mode;
    wipe(password);
    wipe(secretKey);
    await importGate?.future;
    return imported;
  }

  @override
  Future<Result<ImportResult>> restore(
    String backupPath,
    Uint8List password,
    Uint8List secretKey,
  ) async {
    log.add('restore');
    if (restored is Ok<ImportResult>) {
      _session
        ..password = [...password]
        ..state = VaultState.unlocked;
    }
    wipe(password);
    wipe(secretKey);
    await restoreGate?.future;
    return restored;
  }

  @override
  Future<Result<void>> deleteTemporaryFiles() async {
    log.add('deleteTemporaryFiles');
    return const Result.ok(null);
  }
}
