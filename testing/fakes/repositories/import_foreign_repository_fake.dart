import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:vossken_app/data/repositories/import_foreign/import_foreign_repository.dart';
import 'package:vossken_app/domain/models/import_foreign/column_choice.dart';
import 'package:vossken_app/domain/models/import_foreign/direct_transfer.dart';
import 'package:vossken_app/domain/models/import_foreign/foreign_app.dart';
import 'package:vossken_app/domain/models/import_foreign/foreign_import_result.dart';
import 'package:vossken_app/domain/models/import_foreign/foreign_preview.dart';
import 'package:vossken_app/domain/models/import_foreign/import_counts.dart';
import 'package:vossken_app/domain/models/import_foreign/picked_export.dart';
import 'package:vossken_app/utils/bytes.dart';
import 'package:vossken_app/utils/result.dart';

class ImportForeignRepositoryFake extends ImportForeignRepository {
  ImportForeignRepositoryFake({List<String>? log}) : log = log ?? [];

  final List<String> log;

  /// What the next calls end with.
  Result<PickedExport?> picked = const Result.ok(
    PickedExport(handle: 'file', name: 'export.csv', canDelete: true),
  );
  Result<PickedExport?> received = const Result.ok(
    PickedExport(
      handle: 'received',
      name: 'Other',
      canDelete: false,
      isReceived: true,
    ),
  );
  DirectTransfer transfer = const DirectTransfer(systemVersion: '18.6');
  Result<ForeignPreview> Function(ForeignApp app, String password) previewed =
      (app, password) => Result.ok(
        ForeignPreview(
          fileSha256: 'sha',
          app: app,
          passwordProtected: false,
          needsPassword: false,
          folderName: 'Imported',
          counts: const ImportCounts(items: 3, logins: 3),
        ),
      );
  Result<ForeignImportResult> committed = const Result.ok(
    ForeignImportResult(folderId: 'new', folderName: 'Imported', added: 3),
  );
  Result<bool> deleted = const Result.ok(true);

  /// Holds imports back until it completes.
  Completer<void>? commitGate;

  ForeignApp? app;
  String? committedPassword;
  String? committedSha256;
  List<ColumnChoice>? columns;

  @override
  bool hasOffer = false;

  /// As when another app sends its passwords.
  void offer() {
    hasOffer = true;
    notifyListeners();
  }

  @override
  void dropOffer() {
    log.add('dropOffer');
    hasOffer = false;
    notifyListeners();
  }

  @override
  Future<DirectTransfer> directTransfer() async => transfer;

  @override
  Future<Result<PickedExport?>> receive() async {
    log.add('receive');
    hasOffer = false;
    notifyListeners();
    return received;
  }

  @override
  Future<Result<PickedExport?>> pick() async {
    log.add('pick');
    return picked;
  }

  @override
  Future<Result<ForeignPreview>> preview(
    PickedExport export,
    ForeignApp app,
    Uint8List filePassword, {
    required DateTime day,
    List<ColumnChoice>? columns,
  }) async {
    log.add('preview');
    this.app = app;
    this.columns = columns;
    final password = utf8.decode(filePassword);
    wipe(filePassword);
    return previewed(app, password);
  }

  @override
  Future<Result<ForeignImportResult>> commit(
    PickedExport export,
    ForeignApp app,
    Uint8List filePassword, {
    required String fileSha256,
    required DateTime day,
    List<ColumnChoice>? columns,
  }) async {
    log.add('commit');
    committedPassword = utf8.decode(filePassword);
    committedSha256 = fileSha256;
    this.columns = columns;
    wipe(filePassword);
    await commitGate?.future;
    return committed;
  }

  @override
  Future<Result<bool>> delete(PickedExport export) async {
    log.add('delete');
    return deleted;
  }

  @override
  Future<Result<void>> release(PickedExport export) async {
    log.add('release');
    return const Result.ok(null);
  }
}
