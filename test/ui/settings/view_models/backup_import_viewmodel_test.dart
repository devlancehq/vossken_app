import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/backup/backup_info.dart';
import 'package:vossken_app/domain/models/backup/import_mode.dart';
import 'package:vossken_app/domain/models/backup/import_progress.dart';
import 'package:vossken_app/domain/models/backup/import_result.dart';
import 'package:vossken_app/ui/settings/view_models/backup_import_viewmodel.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';

void main() {
  late AppFakes fakes;
  late BackupImportViewModel viewModel;
  var isDisposed = false;

  void dispose() {
    if (!isDisposed) viewModel.dispose();
    isDisposed = true;
  }

  setUp(() {
    fakes = AppFakes()..unlock();
    viewModel = BackupImportViewModel(
      backupRepository: fakes.backups,
      backupImportUseCase: fakes.backupImport,
      autoLockRepository: fakes.autoLock,
    );
    isDisposed = false;
    addTearDown(dispose);
  });

  Result<Never> core(VosskenError error) =>
      Result.error(VosskenException(error, 'Test'));

  void fromAnotherVault() => fakes.backups.infoResult = Result.ok(
    BackupInfo(
      exportedAt: DateTime.utc(2026),
      sameVault: false,
      bytes: 1,
    ),
  );

  Future<void> pick() => viewModel.pick.execute();

  Future<Result<bool>?> import() async {
    await viewModel.import.execute();
    return viewModel.import.result;
  }

  Matcher done(bool isDone) =>
      isA<Ok<bool>>().having((r) => r.value, 'value', isDone);

  test('picks a backup', () async {
    await pick();
    expect(viewModel.fileName, 'vossken-backup');
    expect(viewModel.info!.sameVault, isTrue);
    expect(viewModel.needsSecretKey, isFalse);
    expect(fakes.autoLock.sheets, 1);
    expect(viewModel.canImport, isFalse);
    viewModel.setPassword('right');
    expect(viewModel.canImport, isTrue);
  });

  test('keeps the file when another pick is cancelled', () async {
    await pick();
    viewModel.setPassword('right');
    fakes.backups.picked = const Result.ok(null);
    await pick();
    expect(viewModel.canImport, isTrue);

    fakes.backups.picked = const Result.error(
      AppException(AppError.fileTooLarge),
    );
    await pick();
    expect(viewModel.pick.result, isA<Error<void>>());
    expect(viewModel.canImport, isTrue);
  });

  test('forgets the password when another file is picked', () async {
    await pick();
    viewModel.setPassword('right');
    await pick();
    expect(viewModel.info, isNotNull);
    expect(viewModel.canImport, isFalse);
  });

  test('tells when a file is not a backup', () async {
    fakes.backups.infoResult = core(VosskenError.invalidArgument);
    await pick();
    expect(viewModel.problem, ImportProblem.unusableFile);
    expect(viewModel.info, isNull);

    fakes.backups.picked = const Result.error(
      AppException(AppError.fileTooLarge),
    );
    await pick();
    expect(viewModel.problem, ImportProblem.unusableFile);
  });

  test("imports with this device's Secret Key", () async {
    await pick();
    viewModel
      ..setPassword('right')
      ..setMode(ImportMode.replace);
    expect(await import(), done(true));
    expect(fakes.backups.importedWith, fakes.secretKeys.stored);
    expect(fakes.backups.importedMode, ImportMode.replace);
    expect(viewModel.result!.added, 1);
    expect(viewModel.info, isNull);
  });

  test('needs the Secret Key of another vault', () async {
    fromAnotherVault();
    await pick();
    viewModel.setPassword('right');
    expect(viewModel.canImport, isFalse);
    viewModel.setSecretKey(' V1-KEY ');
    expect(await import(), done(true));
    expect(fakes.backups.importedWith, 'V1-KEY'.codeUnits);
  });

  test('asks for the Secret Key if this device has none', () async {
    fakes.secretKeys.stored = null;
    await pick();
    viewModel.setPassword('right');
    expect(await import(), done(false));
    expect(viewModel.needsSecretKey, isTrue);
    expect(viewModel.problem, isNull);
    viewModel.setSecretKey('V1-KEY');
    expect(await import(), done(true));
  });

  test('can be corrected', () async {
    fromAnotherVault();
    await pick();
    viewModel
      ..setPassword('wrong')
      ..setSecretKey('V1');
    fakes.backups.imported = core(VosskenError.wrongPassword);
    expect(await import(), done(false));
    expect(viewModel.problem, ImportProblem.wrongKeys);
    viewModel.setPassword('right');
    expect(viewModel.problem, isNull);

    fakes.backups.imported = core(VosskenError.invalidArgument);
    expect(await import(), done(false));
    expect(viewModel.problem, ImportProblem.invalidSecretKey);
    expect(viewModel.canImport, isTrue);
  });

  test('needs a new file after other failures', () async {
    await pick();
    viewModel.setPassword('right');
    fakes.backups.imported = core(VosskenError.tampered);
    expect(await import(), done(false));
    expect(viewModel.problem, ImportProblem.damagedFile);
    expect(viewModel.info, isNull);

    await pick();
    viewModel.setPassword('right');
    fakes.backups.imported = core(VosskenError.ioError);
    expect(await import(), isA<Error<bool>>());
    expect(viewModel.info, isNull);
  });

  testWidgets('follows the progress and stays unlocked', (tester) async {
    await pick();
    viewModel.setPassword('right');
    final gate = fakes.backups.importGate = Completer();
    fakes.backups.progress = const ImportProgress(
      step: ImportStep.checking,
      done: 3,
      total: 9,
    );
    final activities = fakes.autoLock.activities;
    final running = viewModel.import.execute();
    await tester.pump(const Duration(milliseconds: 500));
    expect(viewModel.progress.done, 3);
    expect(viewModel.progressValue, closeTo(1 / 3, 0.001));
    expect(fakes.autoLock.activities, greaterThan(activities));
    gate.complete();
    await running;
  });

  group('what an import did', () {
    const result = ImportResult(
      added: 1,
      updated: 2,
      deleted: 3,
      conflicts: 4,
      skipped: 3,
      skippedIds: [],
      skippedUnreadable: 1,
      skippedUnsupported: 2,
      unchanged: 5,
    );

    Future<void> importWith(ImportResult result, ImportMode mode) async {
      fakes.backups.imported = Result.ok(result);
      await pick();
      viewModel
        ..setPassword('right')
        ..setMode(mode);
      expect(await import(), done(true));
    }

    test('is listed after a merge', () async {
      await importWith(result, ImportMode.merge);
      expect(viewModel.wasUpToDate, isFalse);
      expect(viewModel.changes, [
        (ImportChange.added, 1),
        (ImportChange.updated, 2),
        (ImportChange.removed, 3),
        (ImportChange.conflicts, 4),
        (ImportChange.unchanged, 5),
      ]);
      expect(viewModel.warnings, [
        (ImportWarning.unreadable, 1),
        (ImportWarning.unsupported, 2),
      ]);
    });

    test('is listed after a replace', () async {
      await importWith(result, ImportMode.replace);
      expect(viewModel.changes, [
        (ImportChange.removed, 3),
        (ImportChange.restored, 3),
      ]);
    });

    test('is nothing if the vault had it all', () async {
      await importWith(
        const ImportResult(
          added: 0,
          updated: 0,
          deleted: 0,
          conflicts: 0,
          skipped: 0,
          skippedIds: [],
          unchanged: 5,
        ),
        ImportMode.merge,
      );
      expect(viewModel.wasUpToDate, isTrue);
      expect(viewModel.changes, [(ImportChange.unchanged, 5)]);
      expect(viewModel.warnings, isEmpty);
    });
  });

  group('what was deleted here', () {
    setUp(() async {
      fakes.backups.imported = const Result.ok(
        ImportResult(
          added: 0,
          updated: 0,
          deleted: 0,
          conflicts: 0,
          skipped: 0,
          skippedIds: [],
          deletedHereItems: 2,
        ),
      );
      await pick();
      viewModel.setPassword('right');
      await import();
      expect(viewModel.canRestoreDeleted, isTrue);
    });

    test('is brought back once', () async {
      expect(viewModel.wasUpToDate, isFalse);
      expect(viewModel.changes, isEmpty);
      await viewModel.restoreDeleted.execute();
      expect(viewModel.broughtBack!.added, 1);
      expect(viewModel.changes, [(ImportChange.broughtBack, 1)]);
      expect(viewModel.canRestoreDeleted, isFalse);
      dispose();
      expect(fakes.log, isNot(contains('discardDeleted')));
    });

    test('is forgotten when leaving', () {
      dispose();
      expect(fakes.log, contains('discardDeleted'));
    });
  });

  test('leaving deletes the copy', () async {
    await pick();
    expect(fakes.log, isNot(contains('discardPicked')));
    dispose();
    expect(fakes.log, contains('discardPicked'));
  });

  test('leaving during an import cleans up after it', () async {
    await pick();
    viewModel.setPassword('right');
    final gate = fakes.backups.importGate = Completer();
    final running = viewModel.import.execute();
    dispose();
    expect(fakes.log, isNot(contains('discardPicked')));
    gate.complete();
    await running;
    expect(fakes.log, containsAll(['discardPicked', 'discardDeleted']));
  });
}
