import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../../domain/models/folder/folder.dart';
import '../../../domain/models/item/item_summary.dart';

/// A folder or item that can be selected. An item from a newer version of the
/// app can only be deleted.
typedef SelectionEntry = ({String id, bool isFolder, bool canMove});

List<SelectionEntry> selectionEntries(
  Iterable<Folder> folders,
  Iterable<ItemSummary> items,
) => [
  for (final folder in folders) (id: folder.id, isFolder: true, canMove: true),
  for (final item in items)
    (id: item.id, isFolder: false, canMove: !item.unsupported),
];

/// The selected folders and items of one list.
class Selection extends ChangeNotifier {
  bool _disposed = false;
  bool _started = false;
  List<SelectionEntry> _entries = const [];
  Set<String> _ids = const {};

  /// Where a range starts.
  String? _anchorId;

  /// Whether a tap selects. True without a selected entry after [start].
  bool get isActive => _started || _ids.isNotEmpty;

  /// The selected ids.
  Set<String> get ids => _ids;
  int get count => _ids.length;
  int get folderCount => _selected.where((entry) => entry.isFolder).length;
  int get itemCount => count - folderCount;

  Iterable<SelectionEntry> get _selected =>
      _entries.where((entry) => _ids.contains(entry.id));

  bool contains(String id) => _ids.contains(id);

  bool get canMove => _ids.isNotEmpty && _selected.every((e) => e.canMove);
  bool get hasAll => _entries.isNotEmpty && count == _entries.length;

  /// What the list shows now, in its order. Entries that are gone are no
  /// longer selected.
  void setEntries(List<SelectionEntry> entries) {
    _entries = List.unmodifiable(entries);
    final left = {for (final entry in _selected) entry.id};
    final ends = _started && entries.isEmpty;
    if (left.length == count && !ends) return;
    if (ends) _started = false;
    _set(left);
  }

  /// Lets the user pick entries, beginning with [id] unless it is null.
  void start([String? id]) {
    _started = true;
    _anchorId = id;
    _set({..._ids, ?id});
  }

  /// Ends the selection.
  void stop() {
    if (!isActive) return;
    _started = false;
    _anchorId = null;
    _set(const {});
  }

  /// Adds or removes [id]. An empty selection begins with [openId], the entry
  /// that is open next to the list.
  void toggle(String id, {String? openId}) {
    final ids = {..._ids};
    if (ids.isEmpty && openId != id && _has(openId)) ids.add(openId!);
    if (!ids.remove(id)) ids.add(id);
    _anchorId = id;
    _set(ids);
  }

  /// Selects everything from the entry that was picked last, or [openId], to
  /// [id].
  void extendTo(String id, {String? openId}) {
    final anchorId = _has(_anchorId) ? _anchorId : openId;
    final end = _entries.indexWhere((entry) => entry.id == id);
    var start = _entries.indexWhere((entry) => entry.id == anchorId);
    if (end < 0) return;
    if (start < 0) start = end;
    _anchorId = _entries[start].id;
    _set({
      for (final entry in _entries.getRange(
        math.min(start, end),
        math.max(start, end) + 1,
      ))
        entry.id,
    });
  }

  /// Selects only [id], unless it is already part of the selection.
  void include(String id) {
    if (contains(id)) return;
    _anchorId = id;
    _set({id});
  }

  void selectAll() => _set({for (final entry in _entries) entry.id});

  /// Selects everything, or nothing if everything is selected.
  void toggleAll() => hasAll ? _set(const {}) : selectAll();

  bool _has(String? id) => _entries.any((entry) => entry.id == id);

  void _set(Set<String> ids) {
    if (_disposed) return;
    _ids = Set.unmodifiable(ids);
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
