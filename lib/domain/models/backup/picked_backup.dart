import 'package:freezed_annotation/freezed_annotation.dart';

part 'picked_backup.freezed.dart';

/// A backup file the user picked, copied into the app's own folder.
@freezed
abstract class PickedBackup with _$PickedBackup {
  const factory PickedBackup({
    /// Of the copy.
    required String path,

    /// Of the original file.
    required String name,
  }) = _PickedBackup;
}
