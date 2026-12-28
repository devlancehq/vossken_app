import 'package:freezed_annotation/freezed_annotation.dart';

part 'selection_counts.freezed.dart';

/// What deleting a selection removes.
@freezed
abstract class SelectionCounts with _$SelectionCounts {
  const factory SelectionCounts({
    /// The top-most selected folders.
    required int folders,

    /// The names of those folders, in tree order.
    required List<String> folderNames,

    /// Folders inside them.
    required int subfolders,

    /// Every item, including [itemsInside].
    required int items,

    /// Items inside the selected folders.
    required int itemsInside,
  }) = _SelectionCounts;
}
