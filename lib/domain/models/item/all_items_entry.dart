import 'package:freezed_annotation/freezed_annotation.dart';

import 'item_summary.dart';

part 'all_items_entry.freezed.dart';

/// An item and the folder it is in.
@freezed
abstract class AllItemsEntry with _$AllItemsEntry {
  const factory AllItemsEntry({
    required ItemSummary item,

    /// Null at the top level.
    required String? folderId,

    /// Folder names from the top. Empty at the top level.
    required List<String> folderPath,
  }) = _AllItemsEntry;
}
