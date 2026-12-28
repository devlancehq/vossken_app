import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/auto_lock/auto_lock_repository.dart';
import '../../../data/repositories/folder/folder_repository.dart';
import '../../../data/repositories/item/item_repository.dart';
import '../../../domain/models/folder/folder.dart';
import '../../../domain/models/folder/folder_tree.dart';
import '../../../domain/models/folder/record_counts.dart';
import '../../../domain/models/item/all_items_entry.dart';
import '../../../domain/models/item/item_sort.dart';
import '../../../domain/models/item/item_summary.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// What was moved, and the folder it is in now. Null for the top level.
typedef MoveOutcome = ({RecordCounts counts, Folder? folder});

/// Why nothing can be moved into the open folder.
sealed class MoveProblem {
  const MoveProblem();
}

class MoveAlreadyThere extends MoveProblem {
  const MoveAlreadyThere();
}

/// Two folders called [name] would be next to each other.
class MoveNameTaken extends MoveProblem {
  const MoveNameTaken(this.name);

  final String name;
}

/// Lets the user look for the folder that the selection is moved to. Starts
/// where the selection is.
class MoveViewModel extends ChangeNotifier {
  MoveViewModel({
    required Iterable<String> ids,
    required this._itemRepository,
    required this._folderRepository,
    required this._autoLockRepository,
  }) : _ids = Set.unmodifiable(ids) {
    load = Command0(_load);
    move = Command0(_move);
    _changes = [
      _itemRepository.changes.listen((_) => _reload()),
      _folderRepository.changes.listen((_) => _reload()),
    ];
    unawaited(load.execute());
  }

  final Set<String> _ids;
  final ItemRepository _itemRepository;
  final FolderRepository _folderRepository;
  final AutoLockRepository _autoLockRepository;
  late final List<StreamSubscription<void>> _changes;

  late final Command0<void> load;

  /// Moves everything into [folder].
  late final Command0<MoveOutcome> move;

  bool _disposed = false;

  /// Something changed while loading.
  bool _stale = false;
  bool _loaded = false;
  FolderTree _tree = FolderTree.empty;
  List<AllItemsEntry> _entries = const [];
  String? _folderId;
  String _query = '';

  /// What moves by itself, not along with a selected folder.
  List<Folder> _movingFolders = const [];
  List<AllItemsEntry> _movingItems = const [];

  /// False until the folders were read once.
  bool get loaded => _loaded;

  int get count => _ids.length;

  /// The name of the only selected entry. Null if there are more.
  String? get name {
    if (count != 1) return null;
    return _movingFolders.firstOrNull?.name ??
        _movingItems.firstOrNull?.item.name;
  }

  /// The open folder, or null at the top level.
  Folder? get folder => _tree.byId(_folderId);

  /// The folders that [folder] is in, from the top.
  List<Folder> get parents {
    final parents = <Folder>[];
    var parent = _tree.byId(folder?.parentId);
    while (parent != null) {
      parents.insert(0, parent);
      parent = _tree.byId(parent.parentId);
    }
    return parents;
  }

  /// The folders directly in [folder].
  List<Folder> get folders => _tree.childrenOf(folder?.id);

  /// The items directly in [folder].
  List<ItemSummary> get items => [
    for (final entry in _entries)
      if (entry.folderId == folder?.id) entry.item,
  ];

  bool isSelected(String id) => _ids.contains(id);

  /// Whether everything that is selected is directly in the folder with this
  /// [id].
  bool isCurrent(String? id) =>
      _containers.isNotEmpty && _containers.every((other) => other == id);

  Iterable<String?> get _containers => [
    for (final folder in _movingFolders) folder.parentId,
    for (final entry in _movingItems) entry.folderId,
  ];

  /// Folders directly in the folder with this [id].
  int subfolderCount(String id) => _tree.childrenOf(id).length;

  /// Names of the folders that [folder] is in, from the top.
  List<String> parentPathOf(Folder folder) => _tree.pathOf(folder.parentId);

  /// Null when the selection can be moved into [folder].
  MoveProblem? get problem {
    final targetId = folder?.id;
    if (isCurrent(targetId)) return const MoveAlreadyThere();
    final names = {
      for (final folder in folders) folder.name.toLowerCase(),
    };
    for (final folder in _movingFolders) {
      if (folder.parentId != targetId &&
          !names.add(folder.name.toLowerCase())) {
        return MoveNameTaken(folder.name);
      }
    }
    return null;
  }

  bool get canMove => _loaded && problem == null && !move.running;

  /// Opens a folder, or the top level when [id] is null. Ends the search.
  void open(String? id) {
    _folderId = id;
    _query = '';
    notifyListeners();
  }

  /// Opens the folder around [folder].
  void openParent() => open(folder?.parentId);

  String get query => _query.trim();

  void setQuery(String query) {
    if (query == _query) return;
    _autoLockRepository.activity();
    _query = query;
    notifyListeners();
  }

  /// The folders with every word of [query] in their name, except those that
  /// are moved themselves.
  List<Folder> get results {
    if (query.isEmpty) return const [];
    final words = query.toLowerCase().split(RegExp(r'\s+'));
    final moving = {
      for (final folder in _movingFolders) ..._tree.subtreeOf(folder.id),
    };
    return [
      for (final folder in _tree.folders)
        if (!moving.contains(folder.id) &&
            words.every(folder.name.toLowerCase().contains))
          folder,
    ];
  }

  void _reload() {
    if (load.running) {
      _stale = true;
    } else {
      unawaited(load.execute());
    }
  }

  Future<Result<void>> _load() async {
    Result<void> result;
    do {
      _stale = false;
      result = await _read();
    } while (_stale && !_disposed);
    return result;
  }

  Future<Result<void>> _read() async {
    final FolderTree tree;
    switch (await _folderRepository.tree()) {
      case Ok(:final value):
        tree = value;
      case Error(:final error):
        return Result.error(error);
    }
    final List<AllItemsEntry> entries;
    switch (await _itemRepository.listAll(ItemSort.name)) {
      case Ok(:final value):
        entries = value;
      case Error(:final error):
        return Result.error(error);
    }
    if (_disposed || _stale) return const Result.ok(null);

    final inside = {
      for (final folder in tree.folders)
        if (_ids.contains(folder.id)) ...tree.subtreeOf(folder.id),
    };
    _tree = tree;
    _entries = entries;
    _movingFolders = [
      for (final folder in tree.folders)
        if (_ids.contains(folder.id) && !inside.contains(folder.parentId))
          folder,
    ];
    _movingItems = [
      for (final entry in entries)
        if (_ids.contains(entry.item.id) && !inside.contains(entry.folderId))
          entry,
    ];
    if (!_loaded) {
      final first = _containers.firstOrNull;
      if (isCurrent(first)) _folderId = first;
      _loaded = true;
    }
    notifyListeners();
    return const Result.ok(null);
  }

  Future<Result<MoveOutcome>> _move() async {
    final folder = this.folder;
    return switch (await _itemRepository.moveSelection(
      _ids.toList(),
      folder?.id,
    )) {
      Ok(:final value) => Result.ok((counts: value, folder: folder)),
      Error(:final error) => Result.error(error),
    };
  }

  @override
  void dispose() {
    _disposed = true;
    for (final subscription in _changes) {
      unawaited(subscription.cancel());
    }
    load.dispose();
    move.dispose();
    super.dispose();
  }
}
