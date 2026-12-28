import 'dart:typed_data';

import '../../../data/repositories/backup/backup_repository.dart';
import '../../../data/repositories/secret_key/secret_key_repository.dart';
import '../../../utils/bytes.dart';
import '../../../utils/result.dart';
import '../../errors.dart';
import '../../models/backup/import_mode.dart';
import '../../models/backup/import_result.dart';

class BackupImportUseCase {
  const BackupImportUseCase({
    required this._backupRepository,
    required this._secretKeyRepository,
  });

  final BackupRepository _backupRepository;
  final SecretKeyRepository _secretKeyRepository;

  /// Slow. [password] and [secretKey] are the backup's own and are zeroed.
  /// Without a [secretKey], this device's own is used.
  Future<Result<ImportResult>> import(
    String backupPath,
    Uint8List password, {
    required ImportMode mode,
    Uint8List? secretKey,
  }) async {
    var key = secretKey;
    if (key == null) {
      switch (await _secretKeyRepository.read()) {
        case Ok(:final value?):
          key = value;
        case Ok():
          wipe(password);
          return const Result.error(AppException(AppError.secretKeyMissing));
        case Error(:final error):
          wipe(password);
          return Result.error(error);
      }
    }
    return _backupRepository.import(backupPath, password, key, mode);
  }
}
