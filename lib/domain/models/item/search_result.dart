import 'package:freezed_annotation/freezed_annotation.dart';

import 'item_summary.dart';

part 'search_result.freezed.dart';

/// An item that was found.
@freezed
abstract class SearchResult with _$SearchResult {
  const factory SearchResult({
    required ItemSummary item,

    /// Null when the item's name alone matches.
    FieldMatch? match,
  }) = _SearchResult;
}

/// The field that made an item match. The text is a visible value, so it is
/// never printed.
@Freezed(toStringOverride: false)
abstract class FieldMatch with _$FieldMatch {
  const factory FieldMatch({
    required String label,

    /// One line of the value around the match. Null if only the label matched.
    String? text,

    /// Whether the field holds a hidden value.
    required bool hidden,
  }) = _FieldMatch;
}
