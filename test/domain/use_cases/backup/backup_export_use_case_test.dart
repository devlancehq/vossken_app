import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/backup/export_outcome.dart';
import 'package:vossken_app/domain/models/backup/export_result.dart';
import 'package:vossken_app/domain/use_cases/backup/backup_export_use_case.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/fakes/repositories/auto_lock_repository_fake.dart';
import '../../../../testing/fakes/repositories/backup_repository_fake.dart';
import '../../../../testing/fakes/repositories/session_repository_fake.dart';
import '../../../../testing/fakes/repositories/settings_repository_fake.dart';

void main() {
  for (final isRight in [true, false]) {
    test('with a ${isRight ? 'right' : 'wrong'} password', () async {
      final session = SessionRepositoryFake();
      final backups = BackupRepositoryFake(session);
      final autoLock = AutoLockRepositoryFake();
      if (!isRight) {
        session.failNext['verifyPassword'] = const VosskenException(
          VosskenError.wrongPassword,
          'Test',
        );
      }
      final password = Uint8List.fromList([1]);

      final result = await BackupExportUseCase(
        sessionRepository: session,
        backupRepository: backups,
        autoLockRepository: autoLock,
        settingsRepository: SettingsRepositoryFake(),
      ).export(password);

      expect(result is Ok<ExportOutcome>, isRight);
      expect(backups.log, isRight ? ['export'] : isEmpty);
      expect(autoLock.sheets, isRight ? 1 : 0);
      expect(password, [0]);
    });
  }

  const saved = Result<ExportOutcome>.ok(
    ExportOutcome.saved(ExportResult(records: 1, damagedIds: [])),
  );
  final time = DateTime.utc(2026, 12, 25, 12);
  for (final (name, exported, canSave, date) in [
    ('a saved backup', saved, true, time),
    ('a saved backup whose date is not kept', saved, false, time),
    (
      'a cancelled backup',
      const Result<ExportOutcome>.ok(ExportOutcome.cancelled()),
      true,
      null,
    ),
    (
      'a failed backup',
      const Result<ExportOutcome>.error(AppException(AppError.fileFailed)),
      true,
      null,
    ),
  ]) {
    test('the last backup after $name', () async {
      final session = SessionRepositoryFake();
      final settings = SettingsRepositoryFake();
      if (!canSave) {
        settings.failSave = const AppException(AppError.storageUnavailable);
      }
      final result = await BackupExportUseCase(
        sessionRepository: session,
        backupRepository: BackupRepositoryFake(session)..exported = exported,
        autoLockRepository: AutoLockRepositoryFake(),
        settingsRepository: settings,
        now: () => time,
      ).export(Uint8List.fromList([1]));

      expect(result, same(exported));
      expect(settings.settings.lastBackup, date);
    });
  }
}
