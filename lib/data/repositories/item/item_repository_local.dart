import 'dart:convert';
import 'dart:typed_data';

import '../../../domain/errors.dart';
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
import '../../../utils/bytes.dart';
import '../../../utils/result.dart';
import '../../services/vault_session.dart';
import '../folder/folder_mapper.dart';
import 'item_mapper.dart';
import 'item_repository.dart';

class ItemRepositoryLocal implements ItemRepository {
  ItemRepositoryLocal({required this._session});

  final VaultSession _session;

  static const _invalidDraft = AppException(AppError.invalidDraft);

  @override
  Stream<void> get changes => _session.changes;

  @override
  Future<Result<String>> add(ItemDraft draft) async {
    if (!draft.isValid(isNew: true)) return const Result.error(_invalidDraft);
    return _session.runUnlocked(
      (core, vault) async => itemIdFromJson(
        await core.addItem(vault, itemDraftToBytes(draft)),
      ),
      writes: true,
    );
  }

  @override
  Future<Result<VaultItem>> get(String id) => _session.runUnlocked(
    (core, vault) async => itemFromJson(await core.getItem(vault, id)),
  );

  @override
  Future<Result<void>> update(String id, String rev, ItemDraft draft) async {
    if (!draft.isValid(isNew: false)) return const Result.error(_invalidDraft);
    return _session.runUnlocked(
      (core, vault) =>
          core.updateItem(vault, id, rev, itemDraftToBytes(draft)),
      writes: true,
    );
  }

  @override
  Future<Result<void>> delete(String id, String rev) => _session.runUnlocked(
    (core, vault) => core.deleteItem(vault, id, rev),
    writes: true,
  );

  @override
  Future<Result<DuplicateResult>> duplicate(String id, String name) =>
      _session.runUnlocked(
        (core, vault) async => duplicateResultFromJson(
          await core.duplicateItem(vault, id, name),
        ),
        writes: true,
      );

  @override
  Future<Result<void>> move(String id, String rev, String? folderId) =>
      _session.runUnlocked(
        (core, vault) => core.move(vault, id, rev, parentId: folderId),
        writes: true,
      );

  @override
  Future<Result<List<ItemSummary>>> list(String? folderId) =>
      _session.runUnlocked(
        (core, vault) async => itemSummariesFromJson(
          await core.listItems(vault, folderId: folderId),
        ),
      );

  @override
  Future<Result<List<AllItemsEntry>>> listAll(ItemSort sort) =>
      _session.runUnlocked((core, vault) async {
        final tree = folderTreeFromJson(await core.listTree(vault));
        final entries = <AllItemsEntry>[];
        for (final folderId in [null, for (final f in tree.folders) f.id]) {
          final path = tree.pathOf(folderId);
          final json = await core.listItems(vault, folderId: folderId);
          for (final item in itemSummariesFromJson(json)) {
            entries.add(
              AllItemsEntry(item: item, folderId: folderId, folderPath: path),
            );
          }
        }
        switch (sort) {
          case ItemSort.name:
            entries.sort(_byName);
          case ItemSort.recentlyChanged:
            entries.sort(_newestFirst((item) => item.modifiedAt));
          case ItemSort.recentlyAdded:
            entries.sort(_newestFirst((item) => item.createdAt));
          case ItemSort.folder:
          // Already in this order.
        }
        return List.unmodifiable(entries);
      });

  static int _byName(AllItemsEntry a, AllItemsEntry b) {
    final order = a.item.name.toLowerCase().compareTo(
      b.item.name.toLowerCase(),
    );
    return order != 0 ? order : a.item.id.compareTo(b.item.id);
  }

  /// Items without a time come last.
  static Comparator<AllItemsEntry> _newestFirst(
    DateTime? Function(ItemSummary item) timeOf,
  ) => (a, b) {
    final order = switch ((timeOf(a.item), timeOf(b.item))) {
      (final timeA?, final timeB?) => timeB.compareTo(timeA),
      (null, _?) => 1,
      (_?, null) => -1,
      (null, null) => 0,
    };
    return order != 0 ? order : _byName(a, b);
  };

  @override
  Future<Result<List<SearchResult>>> search(String query) async {
    if (query.trim().isEmpty) return const Result.ok([]);
    return _session.runUnlocked(
      (core, vault) async => searchResultsFromJson(
        await core.search(vault, utf8.encode(query)),
      ),
    );
  }

  @override
  Future<Result<String>> reveal(
    String itemId,
    String fieldId,
    FieldPartName part,
  ) => _session.runUnlocked(
    (core, vault) async => valueFromJson(
      await core.reveal(vault, itemId, fieldId, part.name),
    ),
  );

  @override
  Future<Result<String>> copy(
    String itemId,
    String fieldId,
    FieldPartName part,
  ) => _session.runUnlocked(
    (core, vault) async => valueFromJson(
      await core.copy(vault, itemId, fieldId, part.name),
    ),
  );

  @override
  Future<Result<TotpCode>> totpCode(String itemId, String fieldId) =>
      _session.runUnlocked(
        (core, vault) async => totpCodeFromJson(
          await core.totpCode(vault, itemId, fieldId),
        ),
      );

  @override
  Future<Result<TotpCode>> totpPreview(Uint8List value) async {
    try {
      return await _session.runWithoutVault(
        (core) async => totpCodeFromJson(await core.totpPreview(value)),
      );
    } finally {
      wipe(value);
    }
  }

  @override
  Future<Result<RecordCounts>> moveSelection(
    List<String> ids,
    String? folderId,
  ) => _session.runUnlocked(
    (core, vault) async => recordCountsFromJson(
      await core.moveRecords(vault, ids, targetFolderId: folderId),
    ),
    writes: true,
  );

  @override
  Future<Result<SelectionCounts>> previewDelete(List<String> ids) =>
      _session.runUnlocked(
        (core, vault) async => selectionCountsFromJson(
          await core.deletePreview(vault, ids),
        ),
      );

  @override
  Future<Result<SelectionCounts>> deleteSelection(List<String> ids) =>
      _session.runUnlocked(
        (core, vault) async => selectionCountsFromJson(
          await core.deleteRecords(vault, ids),
        ),
        writes: true,
      );
}
