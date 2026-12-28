import 'dart:typed_data';

import '../../../domain/models/folder/record_counts.dart';
import '../../../domain/models/folder/selection_counts.dart';
import '../../../domain/models/item/all_items_entry.dart';
import '../../../domain/models/item/duplicate_result.dart';
import '../../../domain/models/item/field_part_name.dart';
import '../../../domain/models/item/item_draft.dart';
import '../../../domain/models/item/item_sort.dart';
import '../../../domain/models/item/item_summary.dart';
import '../../../domain/models/item/search_result.dart';
import '../../../domain/models/item/totp_code.dart';
import '../../../domain/models/item/vault_item.dart';
import '../../../utils/result.dart';

/// The items of the unlocked vault. Hidden values only come from [reveal],
/// [copy] and [totpCode], one at a time.
///
/// `rev` is the revision an edit is based on. If the item has changed since,
/// the call fails with a conflict and nothing is written.
abstract class ItemRepository {
  /// Fires when items or folders changed, so open lists reload.
  Stream<void> get changes;

  /// Returns the new item's id.
  Future<Result<String>> add(ItemDraft draft);

  Future<Result<VaultItem>> get(String id);

  Future<Result<void>> update(String id, String rev, ItemDraft draft);

  Future<Result<void>> delete(String id, String rev);

  /// Copies the item inside the core. [name] is the copy's name.
  Future<Result<DuplicateResult>> duplicate(String id, String name);

  /// Moves the item into [folderId], or to the top level when it is null.
  Future<Result<void>> move(String id, String rev, String? folderId);

  /// The items directly in [folderId], or at the top level when it is null,
  /// by name.
  Future<Result<List<ItemSummary>>> list(String? folderId);

  /// Every item of the vault.
  Future<Result<List<AllItemsEntry>>> listAll(ItemSort sort);

  /// Finds items by name, label and visible value. A blank query finds
  /// nothing.
  Future<Result<List<SearchResult>>> search(String query);

  /// One value, to show it.
  Future<Result<String>> reveal(
    String itemId,
    String fieldId,
    FieldPartName part,
  );

  /// One value, to copy it.
  Future<Result<String>> copy(
    String itemId,
    String fieldId,
    FieldPartName part,
  );

  Future<Result<TotpCode>> totpCode(String itemId, String fieldId);

  /// The code for a setup key or an otpauth link that isn't saved yet. Needs
  /// no vault. [value] is zeroed when the call ends.
  Future<Result<TotpCode>> totpPreview(Uint8List value);

  /// Moves items and folders into [folderId], or to the top level when it is
  /// null. All or nothing.
  Future<Result<RecordCounts>> moveSelection(
    List<String> ids,
    String? folderId,
  );

  /// What [deleteSelection] would remove.
  Future<Result<SelectionCounts>> previewDelete(List<String> ids);

  /// Deletes items and folders with everything inside. All or nothing.
  Future<Result<SelectionCounts>> deleteSelection(List<String> ids);
}
