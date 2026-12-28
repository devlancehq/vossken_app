import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_core/vossken_core.dart';
import 'package:vossken_files/vossken_files.dart';
import 'package:vossken_paths/vossken_paths.dart';

import 'vossken_core_fake.dart';

/// Paths below a test's own folder.
class TestPaths extends Fake implements VosskenPaths {
  TestPaths(this.root, {this.model = 'Test Phone'});

  final String root;
  String model;
  bool fails = false;

  @override
  Future<String> vaultDirectory() async {
    if (fails) throw const VaultPathException(VaultPathErrorCode.failed);
    return '$root/vault';
  }

  @override
  Future<String> deviceModel() async {
    if (fails) throw const VaultPathException(VaultPathErrorCode.failed);
    return model;
  }
}

/// Pickers that answer at once.
class TestFiles extends Fake implements VosskenFiles {
  /// Null cancels.
  List<int>? picked = [1, 2, 3];
  String pickedName = 'picked.file';
  bool saves = true;
  FilesErrorCode? fails;

  /// Runs while a picker is open.
  Future<void> Function()? whileOpen;

  final savedNames = <String>[];
  final savedBytes = <List<int>>[];
  final calls = <String>[];

  Future<void> _open() async {
    await whileOpen?.call();
    if (fails case final code?) throw FilesException(code);
  }

  @override
  Future<bool> saveCopy({
    required String sourcePath,
    required String suggestedName,
    String mimeType = 'application/octet-stream',
  }) async {
    await _open();
    if (!saves) return false;
    savedNames.add(suggestedName);
    savedBytes.add(await File(sourcePath).readAsBytes());
    return true;
  }

  @override
  Future<PickedCopy?> pickCopy({
    required String destinationDirectory,
    required int maxBytes,
  }) async {
    final bytes = picked;
    if (bytes != null) {
      final copy = File('$destinationDirectory/picked-backup');
      await copy.writeAsBytes(bytes);
      await _open();
      return PickedCopy(path: copy.path, name: pickedName);
    }
    await _open();
    return null;
  }

  @override
  Future<PickedFile?> pickInPlace() async {
    await _open();
    if (picked == null) return null;
    return const PickedFile(
      handle: 'handle-1',
      name: 'passwords.csv',
      canDelete: true,
    );
  }

  @override
  Future<String> beginRead(String handle) async {
    calls.add('beginRead $handle');
    if (fails case final code?) throw FilesException(code);
    return 'fd:7';
  }

  @override
  Future<void> endRead(String handle) async => calls.add('endRead $handle');

  @override
  Future<bool> delete(String handle) async {
    calls.add('delete $handle');
    return true;
  }

  @override
  Future<void> release(String handle) async => calls.add('release $handle');
}

const importResultJson = <String, Object?>{
  'added': 1,
  'updated': 2,
  'deleted': 3,
  'conflicts': 4,
  'skipped': 6,
  'skippedIds': ['a'],
  'skippedReasons': {'unreadable': 1, 'damagedHere': 2, 'unsupported': 3},
  'unchanged': 5,
  'keptNewer': 6,
  'deletedHere': {'items': 7, 'folders': 8},
};

/// Adds the backup and import calls to [VosskenCoreFake].
class TransferCoreFake extends VosskenCoreFake {
  VosskenError? fails;
  Json info = {
    'exportedAt': '2026-01-02T03:04:05.678Z',
    'sameVault': true,
    'bytes': 99,
  };
  Json progress = {'active': true, 'phase': 'checking', 'done': 1, 'total': 4};
  Json foreign = {};

  final requests = <String>[];
  final secrets = <Uint8List>[];
  Json? foreignOptions;

  void _call(String name, [List<Uint8List> consumed = const []]) {
    requests.add(name);
    for (final secret in consumed) {
      secrets.add(secret);
      secret.fillRange(0, secret.length, 0);
    }
    if (fails case final error?) throw VosskenException(error, 'Test');
  }

  @override
  Future<Json> export(VaultHandle vault, String backupPath) async {
    await File(backupPath).writeAsString('backup');
    _call('export');
    return {
      'records': 3,
      'damaged': ['d1'],
    };
  }

  @override
  Future<Json> backupInfo(VaultHandle? vault, String backupPath) async {
    _call(vault == null ? 'backupInfo without vault' : 'backupInfo');
    return info;
  }

  @override
  Future<Json> import(
    VaultHandle vault,
    String backupPath,
    Uint8List password,
    Uint8List secretKey,
    ImportMode mode,
  ) async {
    _call('import ${mode.name}', [password, secretKey]);
    return importResultJson;
  }

  @override
  Future<Json> importRestoreDeleted(
    VaultHandle vault,
    DeletedRecordsAction action,
  ) async {
    _call(action.name);
    return action == DeletedRecordsAction.restore ? importResultJson : {};
  }

  @override
  Future<Json> importProgress(VaultHandle vault) async => progress;

  @override
  Future<({VaultHandle handle, Json result})> restore(
    String vaultPath,
    String backupPath,
    Uint8List password,
    Uint8List secretKey,
  ) async {
    _call('restore', [password, secretKey]);
    final created = await create(vaultPath, Uint8List(0));
    return (handle: created.handle, result: importResultJson);
  }

  @override
  Future<Json> importForeignPreview(
    VaultHandle vault,
    String source,
    String format,
    Json options,
    Uint8List filePassword,
  ) async {
    foreignOptions = options;
    _call('preview $source $format', [filePassword]);
    return foreign;
  }

  @override
  Future<Json> importForeignCommit(
    VaultHandle vault,
    String source,
    String format,
    Json options,
    String fileSha256,
    Uint8List filePassword,
  ) async {
    foreignOptions = options;
    _call('commit $source $format $fileSha256', [filePassword]);
    return foreign;
  }

  @override
  Future<Json> importReceivedPreview(
    VaultHandle vault,
    Uint8List data,
    Json options,
  ) async {
    foreignOptions = options;
    _call('received preview ${data.join(',')}', [data]);
    return foreign;
  }

  @override
  Future<Json> importReceivedCommit(
    VaultHandle vault,
    Uint8List data,
    Json options,
    String dataSha256,
  ) async {
    foreignOptions = options;
    _call('received commit ${data.join(',')} $dataSha256', [data]);
    return foreign;
  }
}
