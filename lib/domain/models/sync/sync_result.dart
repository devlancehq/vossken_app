import 'package:freezed_annotation/freezed_annotation.dart';

part 'sync_result.freezed.dart';

/// What one sync run did.
@freezed
abstract class SyncResult with _$SyncResult {
  const factory SyncResult({
    @Default(0) int added,
    @Default(0) int updated,
    @Default(0) int deleted,

    /// Copies made where both versions of an item were kept.
    @Default(0) int conflictCopies,
    @Default(0) int editBeatDelete,
    @Default(0) int repaired,
    @Default(0) int skipped,

    /// Records from the server that didn't open and were set aside.
    @Default(0) int quarantined,
    @Default(0) int pushed,

    /// Local edits that still have to be sent.
    @Default(0) int pending,

    /// The server had lost history, so everything was sent again.
    @Default(false) bool serverReset,

    /// Changes the server kept back.
    @Default(0) int withheld,

    /// Records the server sent in an older version. They were not used.
    @Default(0) int rolledBack,
  }) = _SyncResult;

  const SyncResult._();

  /// Something in this vault changed.
  bool get changedHere =>
      added + updated + deleted + conflictCopies + editBeatDelete + repaired >
      0;

  /// The server hid changes or sent old ones. The user has to be warned;
  /// this vault's data is not affected.
  bool get serverMisbehaved => withheld + rolledBack > 0;
}
