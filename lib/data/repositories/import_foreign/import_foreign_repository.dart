import 'package:flutter/foundation.dart';

import '../../../domain/models/import_foreign/column_choice.dart';
import '../../../domain/models/import_foreign/direct_transfer.dart';
import '../../../domain/models/import_foreign/foreign_app.dart';
import '../../../domain/models/import_foreign/foreign_import_result.dart';
import '../../../domain/models/import_foreign/foreign_preview.dart';
import '../../../domain/models/import_foreign/picked_export.dart';
import '../../../utils/result.dart';

/// Imports from other password managers.
///
/// The export holds readable passwords, so a file is read where it is, only
/// while a call needs it, and never copied. Nothing from it is kept between
/// [preview] and [commit]. What another app sent is kept in memory until
/// [release].
///
/// Listeners are told when [hasOffer] changes.
abstract class ImportForeignRepository extends ChangeNotifier {
  Future<DirectTransfer> directTransfer();

  /// Another app waits to send its passwords. [receive] takes them.
  bool get hasOffer;

  void dropOffer();

  /// Lets the user pick an export, or returns null if they cancelled. Picking
  /// another one releases the one before.
  Future<Result<PickedExport?>> pick();

  /// Takes what another app offers. Without an offer the system asks the user
  /// for the app, where it can. Null if they cancelled. Leaves the offer alone
  /// while the vault is locked.
  Future<Result<PickedExport?>> receive();

  /// Checks [export] without changing the vault. Slow. If the export was
  /// received, [app] says nothing about what it holds.
  ///
  /// [filePassword] is empty unless the file has one, and is zeroed when the
  /// call ends. [day] is the local day for the new folder's name. [columns]
  /// is only for [ForeignApp.generic].
  Future<Result<ForeignPreview>> preview(
    PickedExport export,
    ForeignApp app,
    Uint8List filePassword, {
    required DateTime day,
    List<ColumnChoice>? columns,
  });

  /// Imports everything or nothing. Refused if the file no longer matches
  /// [fileSha256] from its preview. Slow; [filePassword] is zeroed.
  Future<Result<ForeignImportResult>> commit(
    PickedExport export,
    ForeignApp app,
    Uint8List filePassword, {
    required String fileSha256,
    required DateTime day,
    List<ColumnChoice>? columns,
  });

  /// Deletes the user's export. False if the system didn't allow it.
  Future<Result<bool>> delete(PickedExport export);

  /// Gives up access to [export]. Call it when the flow ends.
  Future<Result<void>> release(PickedExport export);
}
