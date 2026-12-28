import 'dart:typed_data';

import '../../../data/repositories/auto_lock/auto_lock_repository.dart';
import '../../../data/repositories/backup/backup_repository.dart';
import '../../../data/repositories/session/session_repository.dart';
import '../../../data/repositories/settings/settings_repository.dart';
import '../../../utils/result.dart';
import '../../models/backup/export_outcome.dart';

class BackupExportUseCase {
  const BackupExportUseCase({
    required this._sessionRepository,
    required this._backupRepository,
    required this._autoLockRepository,
    required this._settingsRepository,
    this._now = DateTime.now,
  });

  final SessionRepository _sessionRepository;
  final BackupRepository _backupRepository;
  final AutoLockRepository _autoLockRepository;
  final SettingsRepository _settingsRepository;
  final DateTime Function() _now;

  /// Slow. Nothing is written unless [password] is right. It is zeroed.
  Future<Result<ExportOutcome>> export(Uint8List password) async {
    if (await _sessionRepository.verifyPassword(password) case Error(
      :final error,
    )) {
      return Result.error(error);
    }
    final result = await _autoLockRepository.whileSystemSheet(
      _backupRepository.export,
    );
    if (result case Ok(value: ExportSaved())) {
      // The backup is good even if its date can't be saved.
      await _settingsRepository.setLastBackup(_now());
    }
    return result;
  }
}
