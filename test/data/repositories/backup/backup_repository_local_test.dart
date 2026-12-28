import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/backup/backup_repository_local.dart';
import 'package:vossken_app/data/services/file_service.dart';
import 'package:vossken_app/data/services/vault_path_service.dart';
import 'package:vossken_app/data/services/vault_session.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/backup/export_outcome.dart';
import 'package:vossken_app/domain/models/backup/import_mode.dart';
import 'package:vossken_app/domain/models/backup/import_progress.dart';
import 'package:vossken_app/domain/models/backup/import_result.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/utils/result.dart';
import 'package:vossken_core/vossken_core.dart' show FfiVosskenCore;
import 'package:vossken_files/vossken_files.dart';

import '../../../../testing/fakes/transfer_fakes.dart';

T value<T>(Result<T> result) => switch (result) {
  Ok(:final value) => value,
  Error(:final error) => fail('Failed with $error'),
};

Matcher failsWithCore(VosskenError error) => isA<Error<Object?>>().having(
  (r) => (r.error as VosskenException).error,
  'error',
  error,
);

Matcher failsWithApp(AppError error) => isA<Error<Object?>>().having(
  (r) => (r.error as AppException).error,
  'error',
  error,
);

Uint8List bytes(String text) => utf8.encode(text);

void main() {
  late Directory root;
  late TransferCoreFake core;
  late VaultSession session;
  late TestFiles files;
  late TestPaths paths;
  late BackupRepositoryLocal repository;

  BackupRepositoryLocal create(VaultSession session) => BackupRepositoryLocal(
    session: session,
    files: files,
    fileService: const FileService(),
    vaultPathService: VaultPathService(
      paths: paths,
      temporaryDirectory: () async => Directory('${root.path}/cache'),
    ),
    now: () => DateTime(2026, 3, 4),
  );

  List<String> leftovers() => [
    for (final entry in Directory('${root.path}/cache').listSync()) entry.path,
  ];

  Future<void> unlock() async {
    final created = await core.create('unused', bytes('password'));
    await session.attach(created.handle, unlocked: true);
  }

  setUp(() async {
    root = await Directory.systemTemp.createTemp('vossken_backup_test_');
    await Directory('${root.path}/cache').create();
    await Directory('${root.path}/vault').create();
    core = TransferCoreFake();
    session = VaultSession(core: core);
    files = TestFiles();
    paths = TestPaths(root.path);
    repository = create(session);
  });

  tearDown(() async {
    repository.dispose();
    session.dispose();
    await root.delete(recursive: true);
  });

  group('export', () {
    test('saves the backup and leaves no temporary file', () async {
      await unlock();
      final outcome = value(await repository.export()) as ExportSaved;
      expect(outcome.result.records, 3);
      expect(outcome.result.damagedIds, ['d1']);
      expect(files.savedNames, ['vossken-backup-2026-03-04.vossken']);
      expect(utf8.decode(files.savedBytes.single), 'backup');
      expect(leftovers(), isEmpty);
    });

    test('cancelled', () async {
      await unlock();
      files.saves = false;
      expect(value(await repository.export()), isA<ExportCancelled>());
      expect(leftovers(), isEmpty);
    });

    test('a failing core or picker leaves no temporary file', () async {
      await unlock();
      core.fails = VosskenError.ioError;
      expect(
        await repository.export(),
        failsWithCore(VosskenError.ioError),
      );
      expect(leftovers(), isEmpty);

      core.fails = null;
      files.fails = FilesErrorCode.busy;
      expect(
        await repository.export(),
        failsWithApp(AppError.filePickerUnavailable),
      );
      expect(leftovers(), isEmpty);
    });

    test('is refused while locked', () async {
      expect(await repository.export(), failsWithCore(VosskenError.locked));
      expect(core.requests, isEmpty);
      expect(leftovers(), isEmpty);
    });
  });

  group('pick', () {
    test('keeps a private copy until it is discarded', () async {
      final path = value(await repository.pick())!.path;
      expect(File(path).existsSync(), isTrue);
      value(await repository.discardPicked());
      expect(leftovers(), isEmpty);
    });

    test('cancelled or failed leaves nothing', () async {
      files.picked = null;
      expect(value(await repository.pick()), isNull);
      expect(leftovers(), isEmpty);

      files
        ..picked = [1]
        ..fails = FilesErrorCode.tooLarge;
      expect(await repository.pick(), failsWithApp(AppError.fileTooLarge));
      expect(leftovers(), isEmpty);
    });

    test('replaces the copy before it, unless cancelled', () async {
      final first = value(await repository.pick())!.path;
      files.picked = null;
      expect(value(await repository.pick()), isNull);
      expect(File(first).existsSync(), isTrue);

      files.picked = [2];
      final second = value(await repository.pick())!.path;
      expect(File(first).existsSync(), isFalse);
      expect(File(second).existsSync(), isTrue);
      value(await repository.discardPicked());
      expect(leftovers(), isEmpty);
    });

    test('a lock deletes the copy', () async {
      await unlock();
      value(await repository.pick());
      await session.lock();
      await repository.discardPicked();
      expect(leftovers(), isEmpty);
    });

    test('a lock while the picker is open leaves nothing', () async {
      await unlock();
      files.whileOpen = session.lock;
      expect(await repository.pick(), failsWithCore(VosskenError.locked));
      expect(leftovers(), isEmpty);
    });
  });

  test('info reads the backup, and a bad file is deleted', () async {
    await unlock();
    final path = value(await repository.pick())!.path;
    final info = value(await repository.info(path));
    expect(info.exportedAt, DateTime.utc(2026, 1, 2, 3, 4, 5, 678));
    expect((info.sameVault, info.bytes), (true, 99));

    core.info = {...core.info, 'exportedAt': 'yesterday'};
    expect(
      await repository.info(path),
      failsWithCore(VosskenError.internal),
    );
    expect(leftovers(), isEmpty);
  });

  test('info works on a device without a vault', () async {
    session.noVault();
    final path = value(await repository.pick())!.path;
    expect(value(await repository.info(path)).bytes, 99);
    expect(core.requests, ['backupInfo without vault']);

    core.fails = VosskenError.invalidArgument;
    expect(
      await repository.info(path),
      failsWithCore(VosskenError.invalidArgument),
    );
    expect(leftovers(), isEmpty);
  });

  group('import', () {
    test('maps the result, zeroes secrets, deletes the copy', () async {
      await unlock();
      final path = value(await repository.pick())!.path;
      final (password, secretKey) = (bytes('pw'), bytes('sk'));
      var changes = 0;
      final subscription = session.changes.listen((_) => changes++);
      final result = value(
        await repository.import(
          path,
          password,
          secretKey,
          ImportMode.replace,
        ),
      );
      expect(
        result,
        const ImportResult(
          added: 1,
          updated: 2,
          deleted: 3,
          conflicts: 4,
          skipped: 6,
          skippedIds: ['a'],
          skippedUnreadable: 1,
          skippedDamagedHere: 2,
          skippedUnsupported: 3,
          unchanged: 5,
          keptNewer: 6,
          deletedHereItems: 7,
          deletedHereFolders: 8,
        ),
      );
      expect(core.requests.last, 'import replace');
      expect([...password, ...secretKey], everyElement(0));
      expect(leftovers(), isEmpty);
      await pumpEventQueue();
      expect(changes, 1);
      await subscription.cancel();
    });

    test('a wrong password keeps the copy, other failures do not', () async {
      await unlock();
      final path = value(await repository.pick())!.path;
      core.fails = VosskenError.wrongPassword;
      expect(
        await repository.import(
          path,
          bytes('pw'),
          bytes('sk'),
          ImportMode.merge,
        ),
        failsWithCore(VosskenError.wrongPassword),
      );
      expect(File(path).existsSync(), isTrue);

      core.fails = VosskenError.tampered;
      await repository.import(
        path,
        bytes('pw'),
        bytes('sk'),
        ImportMode.merge,
      );
      expect(leftovers(), isEmpty);
    });

    test('while locked, secrets are zeroed and the core not asked', () async {
      final (password, secretKey) = (bytes('pw'), bytes('sk'));
      expect(
        await repository.import(
          'path',
          password,
          secretKey,
          ImportMode.merge,
        ),
        failsWithCore(VosskenError.locked),
      );
      expect([...password, ...secretKey], everyElement(0));
      expect(core.requests, isEmpty);
    });

    test('progress; an unknown step fails', () async {
      await unlock();
      expect(
        value(await repository.importProgress()),
        const ImportProgress(step: ImportStep.checking, done: 1, total: 4),
      );
      core.progress = {...core.progress, 'phase': 'new'};
      expect(
        await repository.importProgress(),
        failsWithCore(VosskenError.internal),
      );
    });

    test('deleted records can be restored or discarded', () async {
      await unlock();
      expect(value(await repository.restoreDeleted()).deletedHere, 15);
      value(await repository.discardDeleted());
      expect(core.requests, ['restore', 'discard']);
    });
  });

  group('restore', () {
    test('opens the new vault and deletes the copy', () async {
      final path = value(await repository.pick())!.path;
      final (password, secretKey) = (bytes('pw'), bytes('sk'));
      value(await repository.restore(path, password, secretKey));
      expect(session.state, VaultState.unlocked);
      expect([...password, ...secretKey], everyElement(0));
      expect(leftovers(), isEmpty);
    });

    test('a wrong password can be tried again', () async {
      final path = value(await repository.pick())!.path;
      core.fails = VosskenError.wrongPassword;
      await repository.restore(path, bytes('pw'), bytes('sk'));
      expect(File(path).existsSync(), isTrue);
      expect(session.isUnlocked, isFalse);
    });

    test('never replaces a vault', () async {
      await unlock();
      expect(
        await repository.restore('path', bytes('pw'), bytes('sk')),
        failsWithCore(VosskenError.conflict),
      );
      expect(core.requests, isEmpty);
    });

    test('fails without a vault folder', () async {
      paths.fails = true;
      expect(
        await repository.restore('path', bytes('pw'), bytes('sk')),
        failsWithApp(AppError.storageUnavailable),
      );
    });
  });

  test('deleteTemporaryFiles removes what a killed app left', () async {
    for (final folder in [
      BackupRepositoryLocal.exportFolder,
      BackupRepositoryLocal.importFolder,
    ]) {
      await File('${root.path}/cache/$folder/old').create(recursive: true);
    }
    value(await repository.deleteTemporaryFiles());
    expect(leftovers(), isEmpty);
  });

  test('export, info, import and restore with the real core', () async {
    final real = await FfiVosskenCore.load();
    final realSession = VaultSession(core: real);
    var realRepository = create(realSession);
    const password = 'correct horse battery staple';
    final created = await real.create(
      '${root.path}/vault/first.vault',
      bytes(password),
    );
    await realSession.attach(created.handle, unlocked: true);
    await real.addFolder(created.handle, 'Kept');

    final saved = value(await realRepository.export()) as ExportSaved;
    expect(saved.result.records, greaterThan(0));
    expect(saved.result.damagedIds, isEmpty);
    files.picked = files.savedBytes.single;

    var path = value(await realRepository.pick())!.path;
    final info = value(await realRepository.info(path));
    expect(info.sameVault, isTrue);
    expect(info.bytes, files.picked!.length);

    expect(
      await realRepository.import(
        path,
        bytes('wrong'),
        bytes(created.secretKey),
        ImportMode.merge,
      ),
      failsWithCore(VosskenError.wrongPassword),
    );
    expect(
      await realRepository.import(
        path,
        bytes(password),
        bytes('V1-TYPO'),
        ImportMode.merge,
      ),
      failsWithCore(VosskenError.invalidArgument),
    );
    final merged = value(
      await realRepository.import(
        path,
        bytes(password),
        bytes(created.secretKey),
        ImportMode.merge,
      ),
    );
    expect(merged.unchanged, saved.result.records);
    expect(
      value(await realRepository.importProgress()),
      ImportProgress.idle,
    );
    expect(leftovers(), isEmpty);

    realRepository.dispose();
    realSession.dispose();
    final newSession = VaultSession(core: real)..noVault();
    realRepository = create(newSession);
    final backup = files.picked;
    files.picked = bytes('notes');
    path = value(await realRepository.pick())!.path;
    expect(
      await realRepository.info(path),
      failsWithCore(VosskenError.invalidArgument),
    );
    files.picked = backup;
    path = value(await realRepository.pick())!.path;
    expect(value(await realRepository.info(path)).sameVault, isFalse);
    final restored = value(
      await realRepository.restore(
        path,
        bytes(password),
        bytes(created.secretKey),
      ),
    );
    expect(restored.added, saved.result.records);
    expect(newSession.isUnlocked, isTrue);
    final tree = value(
      await newSession.run((core, vault) => core.listTree(vault)),
    );
    expect(jsonEncode(tree), contains('Kept'));
    expect(leftovers(), isEmpty);

    // Even if the app doesn't know about the vault, its file isn't replaced.
    final unaware = VaultSession(core: real);
    final unawareRepository = create(unaware);
    path = value(await unawareRepository.pick())!.path;
    expect(
      await unawareRepository.restore(
        path,
        bytes(password),
        bytes(created.secretKey),
      ),
      isA<Error<ImportResult>>(),
    );
    unawareRepository.dispose();
    unaware.dispose();
    realRepository.dispose();
    await newSession.close();
    newSession.dispose();
  }, testOn: 'mac-os');
}
