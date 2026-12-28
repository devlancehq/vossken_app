import 'package:freezed_annotation/freezed_annotation.dart';

import '../item/item_summary.dart';
import 'version_origin.dart';

part 'item_conflict.freezed.dart';

/// An item that was changed in two places, and the copy with the version that
/// didn't win.
@Freezed(toStringOverride: false)
abstract class ItemConflict with _$ItemConflict {
  const factory ItemConflict({
    required ItemSummary item,
    required ItemSummary copy,

    /// Of the version that became [item]. Null when unknown.
    VersionOrigin? itemOrigin,

    /// Of the version in [copy]. Null when unknown.
    VersionOrigin? copyOrigin,
  }) = _ItemConflict;
}
