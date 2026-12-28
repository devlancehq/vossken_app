import 'package:freezed_annotation/freezed_annotation.dart';

import 'item_icon.dart';

part 'item_summary.freezed.dart';

/// One row of a list. The subtitle can be a visible value, so it is never
/// printed.
@Freezed(toStringOverride: false)
abstract class ItemSummary with _$ItemSummary {
  const factory ItemSummary({
    required String id,
    required String name,
    required String subtitle,

    /// Written by a newer version: name and subtitle are empty.
    required bool unsupported,
    required String rev,

    /// Null when unknown.
    DateTime? createdAt,
    DateTime? modifiedAt,
    @Default(ItemIcon.label) ItemIcon icon,
  }) = _ItemSummary;
}
