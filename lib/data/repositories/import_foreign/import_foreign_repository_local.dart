import 'dart:async';
import 'dart:typed_data';

import 'package:vossken_core/vossken_core.dart' show VaultHandle, VosskenCore;
import 'package:vossken_credentials/vossken_credentials.dart';
import 'package:vossken_files/vossken_files.dart';

import '../../../domain/errors.dart';
import '../../../domain/models/import_foreign/column_choice.dart';
import '../../../domain/models/import_foreign/direct_transfer.dart';
import '../../../domain/models/import_foreign/foreign_app.dart';
import '../../../domain/models/import_foreign/foreign_import_result.dart';
import '../../../domain/models/import_foreign/foreign_preview.dart';
import '../../../domain/models/import_foreign/picked_export.dart';
import '../../../utils/bytes.dart';
import '../../../utils/result.dart';
import '../../services/vault_session.dart';
import 'import_foreign_mapper.dart';
import 'import_foreign_repository.dart';

class ImportForeignRepositoryLocal extends ImportForeignRepository {
  ImportForeignRepositoryLocal({
    required this._session,
    required this._files,
    required this._credentials,
  }) {
    _offers = _credentials.offers.listen((_) => _setOffer(true));
    unawaited(_checkOffer());
  }

  final VaultSession _session;
  final VosskenFiles _files;
  final VosskenCredentials _credentials;
  late final StreamSubscription<void> _offers;
  bool _hasOffer = false;
  bool _disposed = false;
  ({String handle, Uint8List data})? _received;
  int _receivedCount = 0;

  /// For an offer that started the app.
  Future<void> _checkOffer() async {
    if (await _credentials.hasOffer()) _setOffer(true);
  }

  void _setOffer(bool value) {
    if (_disposed || value == _hasOffer) return;
    _hasOffer = value;
    notifyListeners();
  }

  @override
  bool get hasOffer => _hasOffer;

  @override
  void dropOffer() => _setOffer(false);

  @override
  Future<DirectTransfer> directTransfer() async => DirectTransfer(
    isAvailable: await _credentials.canReceive(),
    systemVersion: await _credentials.systemVersion(),
  );

  @override
  Future<Result<PickedExport?>> receive() async {
    if (!_session.isUnlocked) {
      return const Result.error(
        VosskenException(VosskenError.locked, 'The vault is locked'),
      );
    }
    _setOffer(false);
    try {
      final received = await _credentials.receive();
      if (received == null) return const Result.ok(null);
      if (_disposed) {
        wipe(received.data);
        return const Result.ok(null);
      }
      _forgetReceived();
      final handle = 'received-${++_receivedCount}';
      _received = (handle: handle, data: received.data);
      return Result.ok(
        PickedExport(
          handle: handle,
          name: received.sender ?? '',
          canDelete: false,
          isReceived: true,
        ),
      );
    } on ReceiveException catch (e) {
      return Result.error(
        AppException(
          e.noSender ? AppError.transferNoSender : AppError.transferFailed,
        ),
      );
    }
  }

  void _forgetReceived() {
    if (_received case final received?) wipe(received.data);
    _received = null;
  }

  @override
  Future<Result<PickedExport?>> pick() => _guard(() async {
    final file = await _files.pickInPlace();
    if (file == null) return null;
    return PickedExport(
      handle: file.handle,
      name: file.name,
      canDelete: file.canDelete,
    );
  });

  @override
  Future<Result<ForeignPreview>> preview(
    PickedExport export,
    ForeignApp app,
    Uint8List filePassword, {
    required DateTime day,
    List<ColumnChoice>? columns,
  }) {
    if (export.isReceived) {
      return _useReceived(
        export,
        (core, vault, data) async => foreignPreviewFromCore(
          await core.importReceivedPreview(vault, data, _dayOnly(day)),
          app,
          format: receivedFormat,
        ),
      );
    }
    return _read(
      export,
      filePassword,
      (core, vault, source) async => foreignPreviewFromCore(
        await core.importForeignPreview(
          vault,
          source,
          foreignFormat(app),
          foreignOptions(app, day, columns),
          filePassword,
        ),
        app,
        format: foreignFormat(app),
      ),
    );
  }

  @override
  Future<Result<ForeignImportResult>> commit(
    PickedExport export,
    ForeignApp app,
    Uint8List filePassword, {
    required String fileSha256,
    required DateTime day,
    List<ColumnChoice>? columns,
  }) {
    if (export.isReceived) {
      return _useReceived(
        export,
        (core, vault, data) async => foreignImportResultFromCore(
          await core.importReceivedCommit(
            vault,
            data,
            _dayOnly(day),
            fileSha256,
          ),
        ),
        writes: true,
      );
    }
    return _read(
      export,
      filePassword,
      (core, vault, source) async => foreignImportResultFromCore(
        await core.importForeignCommit(
          vault,
          source,
          foreignFormat(app),
          foreignOptions(app, day, columns),
          fileSha256,
          filePassword,
        ),
      ),
      writes: true,
    );
  }

  static Map<String, Object?> _dayOnly(DateTime day) => {
    'date': foreignDate(day),
  };

  /// Every call gets its own copy, because the core wipes what it is given.
  Future<Result<T>> _useReceived<T>(
    PickedExport export,
    Future<T> Function(VosskenCore core, VaultHandle vault, Uint8List data)
    call, {
    bool writes = false,
  }) async {
    final received = _received;
    if (received == null || received.handle != export.handle) {
      return const Result.error(AppException(AppError.transferFailed));
    }
    final data = Uint8List.fromList(received.data);
    try {
      return await _session.runUnlocked(
        (core, vault) => call(core, vault, data),
        writes: writes,
      );
    } finally {
      wipe(data);
    }
  }

  @override
  Future<Result<bool>> delete(PickedExport export) =>
      _guard(() => _files.delete(export.handle));

  @override
  Future<Result<void>> release(PickedExport export) async {
    if (!export.isReceived) {
      return _guard(() => _files.release(export.handle));
    }
    if (_received?.handle == export.handle) _forgetReceived();
    return const Result.ok(null);
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_offers.cancel());
    _forgetReceived();
    super.dispose();
  }

  /// Opens [export] for one core call only.
  Future<Result<T>> _read<T>(
    PickedExport export,
    Uint8List filePassword,
    Future<T> Function(VosskenCore core, VaultHandle vault, String source)
    call, {
    bool writes = false,
  }) async {
    try {
      final source = await _files.beginRead(export.handle);
      return await _session.runUnlocked(
        (core, vault) => call(core, vault, source),
        writes: writes,
      );
    } on FilesException catch (e) {
      return Result.error(_fileError(e));
    } finally {
      wipe(filePassword);
      await _guard(() => _files.endRead(export.handle));
    }
  }

  static Future<Result<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Result.ok(await call());
    } on FilesException catch (e) {
      return Result.error(_fileError(e));
    }
  }

  static AppException _fileError(FilesException e) => AppException(
    switch (e.code) {
      FilesErrorCode.unavailable ||
      FilesErrorCode.busy => AppError.filePickerUnavailable,
      FilesErrorCode.tooLarge => AppError.fileTooLarge,
      FilesErrorCode.failed => AppError.fileFailed,
    },
  );
}
