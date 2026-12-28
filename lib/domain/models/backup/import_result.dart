import 'package:freezed_annotation/freezed_annotation.dart';

part 'import_result.freezed.dart';

/// What a restore or an import did.
@freezed
abstract class ImportResult with _$ImportResult {
  const factory ImportResult({
    required int added,
    required int updated,
    required int deleted,

    /// Copies made where both versions of a record were kept.
    required int conflicts,

    /// The sum of the three reasons below.
    required int skipped,
    required List<String> skippedIds,

    /// Damaged in the backup.
    @Default(0) int skippedUnreadable,

    /// Damaged in this vault, and left as it is.
    @Default(0) int skippedDamagedHere,

    /// Written by a newer version of the app.
    @Default(0) int skippedUnsupported,

    @Default(0) int unchanged,

    /// This vault has a newer edit.
    @Default(0) int keptNewer,

    /// Deleted from this vault after the backup was made. These can be
    /// brought back until the next import or lock.
    @Default(0) int deletedHereItems,
    @Default(0) int deletedHereFolders,
  }) = _ImportResult;

  const ImportResult._();

  int get deletedHere => deletedHereItems + deletedHereFolders;
}
