import 'package:freezed_annotation/freezed_annotation.dart';

part 'backup_info.freezed.dart';

/// What a backup file says about itself before any key is used.
@freezed
abstract class BackupInfo with _$BackupInfo {
  const factory BackupInfo({
    required DateTime exportedAt,

    /// The file names this vault. Only the import itself proves it.
    required bool sameVault,
    required int bytes,
  }) = _BackupInfo;
}
