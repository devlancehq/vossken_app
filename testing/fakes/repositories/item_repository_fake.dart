import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/item/item_repository.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/folder/folder_tree.dart';
import 'package:vossken_app/domain/models/folder/record_counts.dart';
import 'package:vossken_app/domain/models/folder/selection_counts.dart';
import 'package:vossken_app/domain/models/item/all_items_entry.dart';
import 'package:vossken_app/domain/models/item/duplicate_result.dart';
import 'package:vossken_app/domain/models/item/field_part.dart';
import 'package:vossken_app/domain/models/item/field_part_name.dart';
import 'package:vossken_app/domain/models/item/field_value.dart';
import 'package:vossken_app/domain/models/item/item_draft.dart';
import 'package:vossken_app/domain/models/item/item_field.dart';
import 'package:vossken_app/domain/models/item/item_icon.dart';
import 'package:vossken_app/domain/models/item/item_sort.dart';
import 'package:vossken_app/domain/models/item/item_summary.dart';
import 'package:vossken_app/domain/models/item/search_result.dart';
import 'package:vossken_app/domain/models/item/totp_code.dart';
import 'package:vossken_app/domain/models/item/vault_item.dart';
import 'package:vossken_app/utils/bytes.dart';
import 'package:vossken_app/utils/result.dart';

import 'folder_repository_fake.dart';

/// Items in memory. Put them in with [seed].
class ItemRepositoryFake extends Fake implements ItemRepository {
  ItemRepositoryFake({List<String>? log, this.folders}) : log = log ?? [];

  final List<String> log;

  /// Needed to move and delete folders in a selection.
  final FolderRepositoryFake? folders;

  /// The next call with this name fails with the error, once.
  final failNext = <String, Exception>{};
  final _changes = StreamController<void>.broadcast(sync: true);
  final _items = <String, VaultItem>{};

  /// What [search] finds besides names, by item id.
  final fieldMatches = <String, FieldMatch>{};

  /// Folder names from the top, by folder id.
  final folderPaths = <String, List<String>>{};

  static const _notFound = VosskenException(VosskenError.notFound, 'Test');
  static const _conflict = VosskenException(VosskenError.conflict, 'Test');

  /// Adds or replaces [items], as if another screen had saved them.
  void seed(List<VaultItem> items) {
    for (final item in items) {
      _items[item.id] = item;
    }
    _changes.add(null);
  }

  @override
  Stream<void> get changes => _changes.stream;

  Result<T> _end<T>(String name, T Function() body, {bool writes = false}) {
    log.add(name);
    final error = failNext.remove(name);
    if (error != null) return Result.error(error);
    try {
      final value = body();
      if (writes) _changes.add(null);
      return Result.ok(value);
    } on VosskenException catch (e) {
      return Result.error(e);
    }
  }

  VaultItem _at(String id, [String? rev]) {
    final item = _items[id];
    if (item == null) throw _notFound;
    if (rev != null && item.rev != rev) throw _conflict;
    return item;
  }

  /// The hidden values of the fields, by field id.
  final secrets = <String, String>{};

  /// The code of every 2FA field.
  String totp = '481093';

  /// What the next duplicate leaves out.
  int skippedPasskeys = 0;

  String _value(String itemId, String fieldId, FieldPartName part) {
    final field = _at(itemId).field(fieldId);
    if (field == null) throw _notFound;
    return secrets[fieldId] ?? field.parts[part]?.value ?? '';
  }

  @override
  Future<Result<String>> reveal(
    String itemId,
    String fieldId,
    FieldPartName part,
  ) async => _end('reveal', () => _value(itemId, fieldId, part));

  @override
  Future<Result<String>> copy(
    String itemId,
    String fieldId,
    FieldPartName part,
  ) async => _end('copy', () => _value(itemId, fieldId, part));

  @override
  Future<Result<TotpCode>> totpCode(String itemId, String fieldId) async =>
      _end('totpCode', () => TotpCode(code: totp, remaining: 30));

  /// The links that [totpPreview] was asked about.
  final previewed = <String>[];

  /// Works for keys of 8 characters or more.
  @override
  Future<Result<TotpCode>> totpPreview(Uint8List value) async {
    final link = utf8.decode(value);
    wipe(value);
    previewed.add(link);
    final query = Uri.parse(link).queryParameters;
    final period = int.parse(query['period'] ?? '30');
    final now = clock.now().millisecondsSinceEpoch ~/ 1000;
    return (query['secret'] ?? '').contains(RegExp(r'^[A-Za-z2-7 ]{8,}$'))
        ? Result.ok(TotpCode(code: totp, remaining: period - now % period))
        : const Result.error(AppException(AppError.invalidDraft));
  }

  @override
  Future<Result<DuplicateResult>> duplicate(String id, String name) async =>
      _end('duplicateItem', () {
        final copy = _at(id).copyWith(id: '$id-copy', rev: '1', name: name);
        _items[copy.id] = copy;
        return DuplicateResult(
          id: copy.id,
          skippedPasskeys: skippedPasskeys,
          skippedUnknown: 0,
        );
      }, writes: true);

  static ItemSummary _summary(VaultItem item) => ItemSummary(
    id: item.id,
    name: item.name,
    subtitle: '',
    unsupported: item.unsupported,
    rev: item.rev,
    createdAt: item.createdAt,
    icon: item.icon,
  );

  List<VaultItem> _where(bool Function(VaultItem item) test) =>
      _items.values.where(test).toList()
        ..sort((a, b) => a.name.compareTo(b.name));

  /// The drafts that were saved, in order.
  final added = <ItemDraft>[];

  @override
  Future<Result<String>> add(ItemDraft draft) async => _end('addItem', () {
    added.add(draft);
    final id = 'new${added.length}';
    _items[id] = VaultItem(
      id: id,
      rev: '1',
      name: draft.name,
      folderId: draft.folderId,
      createdAt: null,
      unsupported: false,
      fields: const [],
      icon: ItemIcon.forKinds(draft.fields.map((f) => f.kind)),
    );
    return id;
  }, writes: true);

  @override
  Future<Result<VaultItem>> get(String id) async =>
      _end('getItem', () => _at(id));

  @override
  Future<Result<List<ItemSummary>>> list(String? folderId) async => _end(
    'listItems',
    () => _where((i) => i.folderId == folderId).map(_summary).toList(),
  );

  /// By name, or backwards in any other order. [folderPaths] has the paths.
  @override
  Future<Result<List<AllItemsEntry>>> listAll(ItemSort sort) async => _end(
    'listAllItems',
    () {
      final entries = [
        for (final item in _where((_) => true))
          AllItemsEntry(
            item: _summary(item),
            folderId: item.folderId,
            folderPath: folderPaths[item.folderId] ?? const [],
          ),
      ];
      return sort == ItemSort.name ? entries : entries.reversed.toList();
    },
  );

  /// By name and [fieldMatches].
  @override
  Future<Result<List<SearchResult>>> search(String query) async =>
      _end('searchItems', () {
        final text = query.trim().toLowerCase();
        if (text.isEmpty) return const [];
        final results = <SearchResult>[];
        for (final item in _where((_) => true)) {
          final match = fieldMatches[item.id];
          if (item.name.toLowerCase().contains(text)) {
            results.add(SearchResult(item: _summary(item)));
          } else if (match != null &&
              '${match.label} ${match.text}'.toLowerCase().contains(text)) {
            results.add(SearchResult(item: _summary(item), match: match));
          }
        }
        return results;
      });

  @override
  Future<Result<void>> move(String id, String rev, String? folderId) async =>
      _end('moveItem', () {
        _items[id] = _at(id, rev).copyWith(folderId: folderId, rev: '$rev+');
      }, writes: true);

  FolderTree get _tree => folders?.current ?? FolderTree.empty;

  /// The selected folders and items that aren't inside another selected
  /// folder, and what is inside.
  ({List<String> folders, List<String> items, Set<String> inside}) _split(
    List<String> ids,
  ) {
    final tree = _tree;
    final inside = {
      for (final id in ids)
        if (tree.byId(id) != null) ...tree.subtreeOf(id),
    };
    for (final id in ids) {
      if (tree.byId(id) == null) _at(id);
    }
    return (
      folders: [
        for (final folder in tree.folders)
          if (ids.contains(folder.id) && !inside.contains(folder.parentId))
            folder.id,
      ],
      items: [
        for (final id in ids)
          if (_items[id] case final item? when !inside.contains(item.folderId))
            id,
      ],
      inside: inside,
    );
  }

  @override
  Future<Result<RecordCounts>> moveSelection(
    List<String> ids,
    String? folderId,
  ) async => _end('moveSelection', () {
    final split = _split(ids);
    for (final id in split.folders) {
      folders!.put(id, folderId);
    }
    for (final id in split.items) {
      _items[id] = _at(id)
          .copyWith(folderId: folderId, rev: '${_at(id).rev}+');
    }
    return RecordCounts(
      folders: split.folders.length,
      items: split.items.length,
    );
  }, writes: true);

  SelectionCounts _counts(List<String> ids) {
    final split = _split(ids);
    final itemsInside = _where((i) => split.inside.contains(i.folderId))
        .length;
    return SelectionCounts(
      folders: split.folders.length,
      folderNames: [for (final id in split.folders) _tree.byId(id)!.name],
      subfolders: split.inside.length - split.folders.length,
      items: split.items.length + itemsInside,
      itemsInside: itemsInside,
    );
  }

  @override
  Future<Result<SelectionCounts>> previewDelete(List<String> ids) async =>
      _end('previewDelete', () => _counts(ids));

  @override
  Future<Result<SelectionCounts>> deleteSelection(List<String> ids) async =>
      _end('deleteSelection', () {
        final counts = _counts(ids);
        final split = _split(ids);
        _items.removeWhere(
          (id, item) =>
              split.items.contains(id) || split.inside.contains(item.folderId),
        );
        folders?.drop(split.inside);
        return counts;
      }, writes: true);

  /// The drafts that changed an item, in order.
  final updated = <ItemDraft>[];

  /// Fields without a visible value stay as they were.
  @override
  Future<Result<void>> update(String id, String rev, ItemDraft draft) async =>
      _end('updateItem', () {
        final item = _at(id, rev);
        updated.add(draft);
        _items[id] = item.copyWith(
          rev: '$rev+',
          name: draft.name,
          folderId: draft.folderId,
          fields: [
            for (final field in draft.fields)
              if (field.value
                  case TextValue(
                    :final text,
                  )
                  when !field.hidden && !field.kind.isAlwaysHidden)
                ItemField(
                  id: field.id ?? field.label,
                  kind: field.kind,
                  label: field.label,
                  hidden: false,
                  readOnly: false,
                  unknown: false,
                  parts: {
                    FieldPartName.value: FieldPart(
                      hidden: false,
                      revealable: true,
                      copyable: true,
                      value: text,
                    ),
                  },
                )
              else if (item.field(field.id ?? '') case final stored?)
                stored.copyWith(label: field.label),
            for (final field in item.fields)
              if (field.readOnly && !draft.removeReadOnly.contains(field.id))
                field,
          ],
        );
      }, writes: true);

  @override
  Future<Result<void>> delete(String id, String rev) async =>
      _end('deleteItem', () {
        _at(id, rev);
        _items.remove(id);
      }, writes: true);
}
