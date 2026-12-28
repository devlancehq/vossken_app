import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/import_foreign/column_choice.dart';
import 'package:vossken_app/domain/models/import_foreign/column_kind.dart';
import 'package:vossken_app/domain/models/import_foreign/foreign_app.dart';
import 'package:vossken_app/domain/models/import_foreign/foreign_column.dart';
import 'package:vossken_app/domain/models/import_foreign/foreign_import_result.dart';
import 'package:vossken_app/domain/models/import_foreign/foreign_preview.dart';
import 'package:vossken_app/domain/models/import_foreign/import_counts.dart';
import 'package:vossken_app/domain/models/import_foreign/not_imported_counts.dart';
import 'package:vossken_app/ui/import_foreign/view_models/import_foreign_viewmodel.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';

void main() {
  late AppFakes fakes;
  late ImportForeignViewModel viewModel;
  var isDisposed = false;

  void dispose() {
    if (!isDisposed) viewModel.dispose();
    isDisposed = true;
  }

  setUp(() {
    fakes = AppFakes()..unlock();
    viewModel = ImportForeignViewModel(
      importForeignRepository: fakes.exports,
      autoLockRepository: fakes.autoLock,
    );
    isDisposed = false;
    addTearDown(dispose);
  });

  Result<Never> core(VosskenError error) =>
      Result.error(VosskenException(error, 'Test'));

  Future<void> pick(ForeignApp app) {
    viewModel.chooseApp(app);
    return viewModel.pick.execute();
  }

  void protect() =>
      fakes.exports.previewed = (app, password) => switch (password) {
        '' || 'right' => Result.ok(
          ForeignPreview(
            fileSha256: 'sha',
            app: app,
            passwordProtected: true,
            needsPassword: password.isEmpty,
            folderName: 'Imported',
            counts: ImportCounts(items: password.isEmpty ? 0 : 2),
          ),
        ),
        _ => core(VosskenError.wrongPassword),
      };

  test('imports what was checked', () async {
    expect(viewModel.step, ForeignImportStep.apps);
    await pick(ForeignApp.brave);
    expect(fakes.exports.app, ForeignApp.brave);
    expect(fakes.autoLock.sheets, 1);
    expect(viewModel.step, ForeignImportStep.check);

    fakes.exports.commitGate = Completer();
    final import = viewModel.import.execute();
    expect(viewModel.step, ForeignImportStep.importing);
    expect(viewModel.canGoBack, isFalse);
    fakes.exports.commitGate!.complete();
    await import;
    expect(fakes.exports.committedSha256, 'sha');
    expect(fakes.exports.columns, isNull);
    expect(viewModel.step, ForeignImportStep.done);
    expect(fakes.log, isNot(contains('release')));

    expect(viewModel.canDelete, isTrue);
    await viewModel.deleteExport.execute();
    expect(viewModel.isDeleted, isTrue);
    expect(viewModel.canDelete, isFalse);
  });

  test('tells when the export could not be deleted', () async {
    await pick(ForeignApp.chrome);
    await viewModel.import.execute();
    fakes.exports.deleted = const Result.ok(false);
    await viewModel.deleteExport.execute();
    expect(viewModel.isDeleted, isFalse);
    expect(viewModel.isDeleteRefused, isTrue);
  });

  test('opens a protected file with its password', () async {
    protect();
    await pick(ForeignApp.bitwarden);
    expect(viewModel.step, ForeignImportStep.password);
    expect(viewModel.canOpenFile, isFalse);

    viewModel.setPassword('wrong');
    await viewModel.openFile.execute();
    expect(viewModel.isPasswordWrong, isTrue);
    expect(viewModel.step, ForeignImportStep.password);
    viewModel.setPassword('right');
    expect(viewModel.isPasswordWrong, isFalse);
    await viewModel.openFile.execute();
    expect(viewModel.step, ForeignImportStep.check);
    await viewModel.import.execute();
    expect(fakes.exports.committedPassword, 'right');
  });

  test('uses the columns the user picked', () async {
    fakes.exports.previewed = (app, _) => Result.ok(
      ForeignPreview(
        fileSha256: 'sha',
        app: app,
        passwordProtected: false,
        needsPassword: false,
        folderName: 'Imported',
        counts: const ImportCounts(items: 1),
        columns: const [
          ForeignColumn(name: 'a', kind: ColumnKind.name),
          ForeignColumn(name: 'pin', kind: ColumnKind.text, hide: true),
        ],
      ),
    );
    await pick(ForeignApp.generic);
    expect(viewModel.step, ForeignImportStep.columns);
    expect(viewModel.columns.clear, throwsUnsupportedError);
    viewModel
      ..setColumnKind(0, ColumnKind.skip)
      ..setColumnHidden(1, false);
    const picked = [
      ColumnChoice(kind: ColumnKind.skip),
      ColumnChoice(kind: ColumnKind.text),
    ];
    expect(viewModel.columns.clear, throwsUnsupportedError);
    await viewModel.applyColumns.execute();
    expect(fakes.exports.columns, picked);
    expect(viewModel.step, ForeignImportStep.check);

    viewModel.back();
    expect(viewModel.step, ForeignImportStep.columns);
    expect(viewModel.columns, picked);
    await viewModel.applyColumns.execute();
    await viewModel.import.execute();
    expect(fakes.exports.columns, picked);
  });

  test('counts what is imported and what is left out', () async {
    const left = NotImportedCounts(passkeys: 2, identities: 1, other: 3);
    fakes.exports
      ..previewed = ((app, _) => Result.ok(
        ForeignPreview(
          fileSha256: 'sha',
          app: app,
          passwordProtected: false,
          needsPassword: false,
          folderName: 'Imported',
          counts: const ImportCounts(items: 9, logins: 8, notes: 1),
          notImported: left,
          // The identity, the three others and one unreadable row.
          skippedCount: 5,
        ),
      ))
      ..committed = const Result.ok(
        ForeignImportResult(
          folderId: 'new',
          folderName: 'Imported',
          added: 9,
          counts: ImportCounts(items: 9, folders: 6),
          notImported: left,
          skippedCount: 5,
        ),
      );
    await pick(ForeignApp.bitwarden);
    expect(viewModel.rowCount, 14);
    expect(viewModel.willAdd, [
      (ForeignCount.logins, 8),
      (ForeignCount.notes, 1),
    ]);
    expect(viewModel.wontAdd, [
      (ForeignCount.passkeys, 2),
      (ForeignCount.identities, 1),
      (ForeignCount.other, 3),
      (ForeignCount.badRows, 1),
    ]);

    await viewModel.import.execute();
    expect(viewModel.happened, [
      (ForeignCount.added, 9),
      (ForeignCount.foldersAdded, 7),
      (ForeignCount.notImported, 5),
      (ForeignCount.passkeysLeft, 2),
    ]);
  });

  test('says why a file can not be used and lets go of it', () async {
    for (final (error, problem) in [
      (VosskenError.importFormat, ExportProblem.wrongFormat),
      (VosskenError.importRestricted, ExportProblem.restricted),
      (VosskenError.importTooLarge, ExportProblem.tooLarge),
      (VosskenError.ioError, ExportProblem.unreadable),
    ]) {
      fakes.log.clear();
      fakes.exports.previewed = (_, _) => core(error);
      await pick(ForeignApp.chrome);
      expect(viewModel.problem, problem);
      expect(viewModel.step, ForeignImportStep.instructions);
      expect(viewModel.preview, isNull);
      expect(fakes.log, contains('release'));
    }
    viewModel.back();
    expect(viewModel.step, ForeignImportStep.apps);
    expect(viewModel.problem, isNull);
  });

  test('starts again when the file changed', () async {
    await pick(ForeignApp.chrome);
    fakes.exports.committed = core(VosskenError.importChanged);
    await viewModel.import.execute();
    expect(viewModel.problem, ExportProblem.changed);
    expect(viewModel.step, ForeignImportStep.instructions);
  });

  test('keeps the file when another pick is cancelled', () async {
    await pick(ForeignApp.chrome);
    fakes.exports.picked = const Result.ok(null);
    await viewModel.pick.execute();
    expect(viewModel.step, ForeignImportStep.check);
    expect(viewModel.fileName, 'export.csv');
  });

  test('keeps the check after another error', () async {
    await pick(ForeignApp.chrome);
    fakes.exports.committed = core(VosskenError.internal);
    await viewModel.import.execute();
    expect(viewModel.import.result, isA<Error<void>>());
    expect(viewModel.step, ForeignImportStep.check);
  });

  test('releases the file at the end', () async {
    await pick(ForeignApp.chrome);
    dispose();
    expect(fakes.log.last, 'release');
  });

  test('releases the file after an import that is left', () async {
    await pick(ForeignApp.chrome);
    fakes.exports.commitGate = Completer();
    final import = viewModel.import.execute();
    dispose();
    expect(fakes.log, isNot(contains('release')));
    fakes.exports.commitGate!.complete();
    await import;
    expect(fakes.log.last, 'release');
  });

  Result<ForeignPreview> sent(ForeignApp app, String _) => Result.ok(
    ForeignPreview(
      fileSha256: 'sha',
      app: app,
      sender: 'Other',
      passwordProtected: false,
      needsPassword: false,
      folderName: 'Imported',
      counts: const ImportCounts(items: 3, logins: 3, passkeys: 2),
      notImported: const NotImportedCounts(passkeys: 1),
    ),
  );

  test('asks another app for its passwords', () async {
    fakes.exports.previewed = sent;
    viewModel.chooseApp(ForeignApp.google);
    await viewModel.receive.execute();
    expect(fakes.autoLock.sheets, 1);
    expect(viewModel.step, ForeignImportStep.check);
    expect(viewModel.isReceived, isTrue);
    expect(viewModel.willAdd, [
      (ForeignCount.logins, 3),
      (ForeignCount.passkeys, 2),
    ]);
    expect(viewModel.wontAdd, [(ForeignCount.passkeys, 1)]);
    await viewModel.import.execute();
    expect(viewModel.step, ForeignImportStep.done);
    expect(viewModel.canDelete, isFalse);
  });

  test('stays on the page when nothing comes', () async {
    viewModel.chooseApp(ForeignApp.google);
    fakes.exports.received = const Result.ok(null);
    await viewModel.receive.execute();
    expect(viewModel.step, ForeignImportStep.instructions);
    expect(viewModel.problem, isNull);
    for (final (error, problem) in [
      (AppError.transferNoSender, ExportProblem.noSender),
      (AppError.transferFailed, ExportProblem.notReceived),
    ]) {
      fakes.exports.received = Result.error(AppException(error));
      await viewModel.receive.execute();
      expect(viewModel.problem, problem);
      expect(viewModel.step, ForeignImportStep.instructions);
    }
  });

  test('tells when the received data is unusable', () async {
    viewModel.chooseApp(ForeignApp.google);
    for (final (error, problem) in [
      (VosskenError.importFormat, ExportProblem.receivedWrongFormat),
      (VosskenError.importTooLarge, ExportProblem.receivedTooLarge),
    ]) {
      fakes.exports.previewed = (_, _) => core(error);
      await viewModel.receive.execute();
      expect(viewModel.problem, problem);
    }
  });

  test('uses a file instead and goes back', () {
    viewModel
      ..chooseApp(ForeignApp.google)
      ..useFile();
    expect(viewModel.usesFile, isTrue);
    viewModel.back();
    expect(viewModel.usesFile, isFalse);
    expect(viewModel.step, ForeignImportStep.instructions);
    viewModel.back();
    expect(viewModel.step, ForeignImportStep.apps);
  });

  test('takes an offer by itself', () async {
    fakes.exports.previewed = sent;
    await pick(ForeignApp.chrome);
    fakes.exports.offer();
    await pumpEventQueue();
    expect(fakes.autoLock.shown, 1);
    expect(fakes.log, containsAllInOrder(['release', 'receive', 'preview']));
    expect(viewModel.app, ForeignApp.apple);
    expect(viewModel.step, ForeignImportStep.check);
  });

  test('takes an offer once a running import is done', () async {
    await pick(ForeignApp.chrome);
    fakes.exports.commitGate = Completer();
    final import = viewModel.import.execute();
    fakes.exports.offer();
    await pumpEventQueue();
    expect(fakes.log, isNot(contains('receive')));
    fakes.exports.commitGate!.complete();
    await import;
    await pumpEventQueue();
    expect(fakes.log, contains('receive'));
    expect(viewModel.step, ForeignImportStep.check);
    expect(viewModel.result, isNull);
  });
}
