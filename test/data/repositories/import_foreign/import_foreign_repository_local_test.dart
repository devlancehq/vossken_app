import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/import_foreign/import_foreign_repository_local.dart';
import 'package:vossken_app/data/services/vault_session.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/import_foreign/column_choice.dart';
import 'package:vossken_app/domain/models/import_foreign/column_kind.dart';
import 'package:vossken_app/domain/models/import_foreign/foreign_app.dart';
import 'package:vossken_app/domain/models/import_foreign/foreign_column.dart';
import 'package:vossken_app/domain/models/import_foreign/picked_export.dart';
import 'package:vossken_app/domain/models/import_foreign/row_note.dart';
import 'package:vossken_app/utils/result.dart';
import 'package:vossken_core/vossken_core.dart' show FfiVosskenCore;
import 'package:vossken_credentials/vossken_credentials.dart';
import 'package:vossken_files/vossken_files.dart';

import '../../../../testing/fakes/transfer_fakes.dart';
import '../../../../testing/fakes/vossken_credentials_fake.dart';

T value<T>(Result<T> result) => switch (result) {
  Ok(:final value) => value,
  Error(:final error) => fail('Failed with $error'),
};

/// Reads a real file instead of `fd:7`.
class _FileOnDisk extends TestFiles {
  _FileOnDisk(this.path);

  final String path;

  @override
  Future<String> beginRead(String handle) async {
    await super.beginRead(handle);
    return path;
  }
}

const _counts = {
  'items': 2,
  'logins': 1,
  'cards': 1,
  'notes': 0,
  'sshKeys': 0,
  'folders': 3,
  'passkeys': 0,
};
const _notImported = {
  'passkeys': 1,
  'attachments': 0,
  'identities': 0,
  'other': 0,
};
const _preview = <String, Object?>{
  'fileSha256': 'abc',
  'format': 'generic-csv',
  'passwordProtected': false,
  'needsPassword': false,
  'folderName': 'New folder',
  'counts': _counts,
  'notImported': _notImported,
  'columns': [
    {'name': 'Title', 'kind': 'name'},
    {'name': 'PIN', 'kind': 'text', 'hide': true},
  ],
  'skipped': [
    {'row': 4, 'reason': 'empty'},
    {'row': 5, 'reason': 'something new'},
  ],
  'skippedCount': 2,
  'warnings': [
    {'row': 6, 'reason': 'totpUnreadable'},
  ],
  'warningCount': 1,
};

void main() {
  const export = PickedExport(
    handle: 'handle-1',
    name: 'passwords.csv',
    canDelete: true,
  );
  final day = DateTime(2026, 3, 4, 23, 59);

  late TransferCoreFake core;
  late VaultSession session;
  late TestFiles files;
  late VosskenCredentialsFake credentials;
  late ImportForeignRepositoryLocal repository;

  setUp(() async {
    core = TransferCoreFake()..foreign = _preview;
    session = VaultSession(core: core);
    files = TestFiles();
    credentials = VosskenCredentialsFake();
    repository = ImportForeignRepositoryLocal(
      session: session,
      files: files,
      credentials: credentials,
    );
    final created = await core.create('unused', Uint8List(0));
    await session.attach(created.handle, unlocked: true);
  });

  tearDown(() {
    repository.dispose();
    session.dispose();
  });

  const bothEnds = ['beginRead handle-1', 'endRead handle-1'];

  test('pick, cancel, delete and release', () async {
    expect(value(await repository.pick()), export);
    files.picked = null;
    expect(value(await repository.pick()), isNull);
    expect(value(await repository.delete(export)), isTrue);
    value(await repository.release(export));
    expect(files.calls, ['delete handle-1', 'release handle-1']);
  });

  test('a preview reads the file once and maps what was found', () async {
    final password = utf8.encode('file password');
    final preview = value(
      await repository.preview(
        export,
        ForeignApp.generic,
        password,
        day: day,
        columns: const [
          ColumnChoice(kind: ColumnKind.name),
          ColumnChoice(kind: ColumnKind.text, hide: true),
        ],
      ),
    );
    expect(core.requests, ['preview fd:7 generic-csv']);
    expect(core.foreignOptions, {
      'date': '2026-03-04',
      'columns': [
        {'kind': 'name', 'hide': false},
        {'kind': 'text', 'hide': true},
      ],
    });
    expect(files.calls, bothEnds);
    expect(password, everyElement(0));
    expect(preview.app, ForeignApp.generic);
    expect(preview.counts.folders, 3);
    expect(preview.notImported.isEmpty, isFalse);
    expect(preview.columns, const [
      ForeignColumn(name: 'Title', kind: ColumnKind.name),
      ForeignColumn(name: 'PIN', kind: ColumnKind.text, hide: true),
    ]);
    expect(preview.skipped, const [
      RowNote(row: 4, reason: RowReason.empty),
      RowNote(row: 5, reason: RowReason.unknown),
    ]);
    expect(preview.warnings.single.reason, RowReason.totpUnreadable);
  });

  test(
    'the file is closed when the core fails or the vault is locked',
    () async {
      core.fails = VosskenError.importFormat;
      final failed = await repository.preview(
        export,
        ForeignApp.chrome,
        Uint8List(0),
        day: day,
      );
      expect(failed, isA<Error<Object?>>());
      expect(files.calls, bothEnds);

      files.calls.clear();
      core.requests.clear();
      await session.lock();
      final password = utf8.encode('file password');
      await repository.commit(
        export,
        ForeignApp.chrome,
        password,
        fileSha256: 'abc',
        day: day,
      );
      expect(core.requests, isEmpty);
      expect(files.calls, bothEnds);
      expect(password, everyElement(0));
    },
  );

  test('a file that does not open never reaches the core', () async {
    files.fails = FilesErrorCode.failed;
    final password = utf8.encode('file password');
    final result = await repository.preview(
      export,
      ForeignApp.bitwarden,
      password,
      day: day,
    );
    expect(
      result,
      isA<Error<Object?>>().having(
        (r) => (r.error as AppException).error,
        'error',
        AppError.fileFailed,
      ),
    );
    expect(core.requests, isEmpty);
    expect(files.calls, bothEnds);
    expect(password, everyElement(0));
  });

  test('a commit is announced', () async {
    core.foreign = <String, Object?>{
      ..._preview,
      'folderId': 'folder',
      'added': 2,
    };
    final changed = expectLater(session.changes, emits(null));
    final result = value(
      await repository.commit(
        export,
        ForeignApp.chrome,
        Uint8List(0),
        fileSha256: 'abc',
        day: day,
      ),
    );
    expect(core.requests, ['commit fd:7 chrome-csv abc']);
    expect(core.foreignOptions, {'date': '2026-03-04'});
    expect((result.folderId, result.checked), ('folder', 4));
    await changed;
  });

  test('an unknown format fails', () async {
    core.foreign = <String, Object?>{..._preview, 'format': 'other'};
    expect(
      await repository.preview(
        export,
        ForeignApp.chrome,
        Uint8List(0),
        day: day,
      ),
      isA<Error<Object?>>(),
    );
  });

  test('preview and commit with the real core', () async {
    final root = await Directory.systemTemp.createTemp('vossken_import_test_');
    addTearDown(() => root.delete(recursive: true));
    final csv = File('${root.path}/passwords.csv');
    await csv.writeAsString(
      'name,url,username,password,note\n'
      'Example,https://example.com,user,test value,\n',
    );
    final real = await FfiVosskenCore.load();
    final realSession = VaultSession(core: real);
    final created = await real.create(
      '${root.path}/test.vault',
      utf8.encode('correct horse battery staple'),
    );
    await realSession.attach(created.handle, unlocked: true);
    final realRepository = ImportForeignRepositoryLocal(
      session: realSession,
      files: _FileOnDisk(await csv.resolveSymbolicLinks()),
      credentials: credentials,
    );

    final preview = value(
      await realRepository.preview(
        export,
        ForeignApp.chrome,
        Uint8List(0),
        day: day,
      ),
    );
    expect(preview.counts.logins, 1);
    final generic = value(
      await realRepository.preview(
        export,
        ForeignApp.generic,
        Uint8List(0),
        day: day,
      ),
    );
    expect(generic.columns, hasLength(5));
    expect(generic.columns.map((c) => c.kind), everyElement(isNotNull));

    final imported = value(
      await realRepository.commit(
        export,
        ForeignApp.chrome,
        Uint8List(0),
        fileSha256: preview.fileSha256,
        day: day,
      ),
    );
    expect(imported.added, 1);

    await csv.writeAsString('name,url,username,password,note\nB,,b,c,\n');
    final changed = await realRepository.commit(
      export,
      ForeignApp.chrome,
      Uint8List(0),
      fileSha256: preview.fileSha256,
      day: day,
    );
    expect(
      changed,
      isA<Error<Object?>>().having(
        (r) => (r.error as VosskenException).error,
        'error',
        VosskenError.importChanged,
      ),
    );

    const secret = 'test value 2';
    credentials.received = ReceivedCredentials(
      data: utf8.encode(
        jsonEncode({
          'version': {'major': 1, 'minor': 0},
          'exporterRpId': 'example.com',
          'exporterDisplayName': 'Other App',
          'timestamp': 1798414660.5,
          'accounts': [
            {
              'id': 'QQ',
              'username': '',
              'email': '',
              'collections': <Object>[],
              'items': [
                {
                  'id': 'a',
                  'title': 'Example',
                  'credentials': [
                    {
                      'type': 'basic-auth',
                      'username': {'fieldType': 'string', 'value': 'user'},
                      'password': {
                        'fieldType': 'concealed-string',
                        'value': secret,
                      },
                    },
                  ],
                },
              ],
            },
          ],
        }),
      ),
    );
    final sent = value(await realRepository.receive())!;
    final sentPreview = value(
      await realRepository.preview(
        sent,
        ForeignApp.apple,
        Uint8List(0),
        day: day,
      ),
    );
    expect(sentPreview.sender, 'Other App');
    expect(sentPreview.counts.logins, 1);
    final sentResult = value(
      await realRepository.commit(
        sent,
        ForeignApp.apple,
        Uint8List(0),
        fileSha256: sentPreview.fileSha256,
        day: day,
      ),
    );
    expect(sentResult.added, 1);
    expect(sentResult.folderName, 'Imported from Other App · 2026-03-04');
    await realSession.close();
    realSession.dispose();
  }, testOn: 'mac-os');

  group('received data', () {
    final data = Uint8List.fromList([1, 2, 3]);

    setUp(() {
      core.foreign = {
        ..._preview,
        'format': 'received',
        'app': 'Other App',
        'folderId': 'folder',
        'added': 2,
        'counts': {..._counts, 'passkeys': 4},
      };
      data.setAll(0, [1, 2, 3]);
      credentials.received = ReceivedCredentials(data: data, sender: 'Other');
    });

    test('is checked, imported and wiped', () async {
      final sent = value(await repository.receive())!;
      expect(
        (sent.name, sent.isReceived, sent.canDelete),
        (
          'Other',
          true,
          false,
        ),
      );
      final preview = value(
        await repository.preview(
          sent,
          ForeignApp.apple,
          Uint8List(0),
          day: day,
        ),
      );
      expect(preview.sender, 'Other App');
      expect(preview.counts.passkeys, 4);
      expect(core.foreignOptions, {'date': '2026-03-04'});
      value(
        await repository.commit(
          sent,
          ForeignApp.apple,
          Uint8List(0),
          fileSha256: 'abc',
          day: day,
        ),
      );
      expect(core.requests, [
        'received preview 1,2,3',
        'received commit 1,2,3 abc',
      ]);
      expect(files.calls, isEmpty);
      expect(data, [1, 2, 3]);
      value(await repository.release(sent));
      expect(data, everyElement(0));
      expect(
        await repository.preview(
          sent,
          ForeignApp.apple,
          Uint8List(0),
          day: day,
        ),
        isA<Error<Object?>>(),
      );
    });

    test('is wiped when more arrives', () async {
      await repository.receive();
      credentials.received = ReceivedCredentials(data: Uint8List(1));
      expect(value(await repository.receive())!.name, isEmpty);
      expect(data, everyElement(0));
    });

    test('waits for the unlock', () async {
      credentials.offered.add(null);
      await pumpEventQueue();
      expect(repository.hasOffer, isTrue);
      await session.lock();
      expect(
        await repository.receive(),
        isA<Error<Object?>>().having(
          (r) => (r.error as VosskenException).error,
          'error',
          VosskenError.locked,
        ),
      );
      expect(repository.hasOffer, isTrue);
    });

    test('an offer is taken once', () async {
      var changes = 0;
      repository.addListener(() => changes++);
      credentials.offered.add(null);
      await pumpEventQueue();
      expect(value(await repository.receive()), isNotNull);
      expect(repository.hasOffer, isFalse);
      expect(changes, 2);
    });

    test('an offer that started the app is found', () async {
      credentials.hasOfferValue = true;
      final started = ImportForeignRepositoryLocal(
        session: session,
        files: files,
        credentials: credentials,
      );
      addTearDown(started.dispose);
      await pumpEventQueue();
      expect(started.hasOffer, isTrue);
      started.dropOffer();
      expect(started.hasOffer, isFalse);
    });

    test('tells why nothing came', () async {
      for (final (noSender, error) in [
        (true, AppError.transferNoSender),
        (false, AppError.transferFailed),
      ]) {
        credentials.receiveError = ReceiveException(noSender: noSender);
        expect(
          await repository.receive(),
          isA<Error<Object?>>().having(
            (r) => (r.error as AppException).error,
            'error',
            error,
          ),
        );
      }
      credentials
        ..receiveError = null
        ..received = null;
      expect(value(await repository.receive()), isNull);
    });
  });

  test('tells whether apps can send their passwords', () async {
    final transfer = value(Result.ok(await repository.directTransfer()));
    expect((transfer.isAvailable, transfer.systemVersion), (true, '18.6'));
  });

  test('apps that share a format are told apart', () async {
    core.foreign = {..._preview, 'format': 'chrome-csv'};
    for (final app in [ForeignApp.brave, ForeignApp.edge, ForeignApp.google]) {
      final preview = value(
        await repository.preview(export, app, Uint8List(0), day: day),
      );
      expect(preview.app, app);
      expect(core.requests.last, 'preview fd:7 chrome-csv');
      expect(core.foreignOptions, {'date': '2026-03-04', 'app': app.name});
    }
  });
}
