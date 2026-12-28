import 'package:vossken_core/vossken_core.dart' as core;

import '../../../domain/models/backup/backup_info.dart';
import '../../../domain/models/backup/export_result.dart';
import '../../../domain/models/backup/import_mode.dart';
import '../../../domain/models/backup/import_progress.dart';
import '../../../domain/models/backup/import_result.dart';
import '../../services/core_json.dart' as json;

ExportResult exportResultFromCore(core.Json data) => ExportResult(
  records: json.integer(data, 'records'),
  damagedIds: json.strings(data['damaged']),
);

BackupInfo backupInfoFromCore(core.Json data) => BackupInfo(
  exportedAt: DateTime.parse(json.str(data, 'exportedAt')).toUtc(),
  sameVault: json.boolean(data, 'sameVault'),
  bytes: json.integer(data, 'bytes'),
);

ImportProgress importProgressFromCore(core.Json data) => ImportProgress(
  step:
      ImportStep.values.asNameMap()[json.str(data, 'phase')] ??
      json.malformed(),
  done: json.integer(data, 'done'),
  total: json.integer(data, 'total'),
);

ImportResult importResultFromCore(core.Json data) {
  final reasons = json.map(data['skippedReasons']);
  final deletedHere = json.map(data['deletedHere']);
  return ImportResult(
    added: json.integer(data, 'added'),
    updated: json.integer(data, 'updated'),
    deleted: json.integer(data, 'deleted'),
    conflicts: json.integer(data, 'conflicts'),
    skipped: json.integer(data, 'skipped'),
    skippedIds: json.strings(data['skippedIds']),
    skippedUnreadable: json.integer(reasons, 'unreadable'),
    skippedDamagedHere: json.integer(reasons, 'damagedHere'),
    skippedUnsupported: json.integer(reasons, 'unsupported'),
    unchanged: json.integer(data, 'unchanged'),
    keptNewer: json.integer(data, 'keptNewer'),
    deletedHereItems: json.integer(deletedHere, 'items'),
    deletedHereFolders: json.integer(deletedHere, 'folders'),
  );
}

core.ImportMode importModeToCore(ImportMode mode) => switch (mode) {
  ImportMode.merge => core.ImportMode.merge,
  ImportMode.replace => core.ImportMode.replace,
};
