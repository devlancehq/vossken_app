import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/folder/folder_repository.dart';
import '../../../data/repositories/item/item_repository.dart';
import '../../../domain/models/folder/folder.dart';
import '../../../domain/models/folder/folder_tree.dart';
import '../../../domain/models/item/item_summary.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';
import '../../selection/view_models/selection.dart';

/// One folder on a page of its own. Loads it again whenever something changes.
class FolderViewModel extends ChangeNotifier {
  FolderViewModel({
    required this.folderId,
    required this._itemRepository,
    required this._folderRepository,
  }) {
    load = Command0(_load);
    _changes = [
      _itemRepository.changes.listen((_) => _reload()),
      _folderRepository.changes.listen((_) => _reload()),
    ];
    unawaited(load.execute());
  }

  final String folderId;
  final ItemRepository _itemRepository;
  final FolderRepository _folderRepository;
  late final List<StreamSubscription<void>> _changes;

  late final Command0<void> load;
  final selection = Selection();

  bool _disposed = false;

  /// Something changed while loading.
  bool _stale = false;
  bool _isGone = false;
  FolderTree _tree = FolderTree.empty;
  Folder? _folder;
  List<ItemSummary> _items = const [];

  /// Null until it was read once. Stays when the folder [isGone].
  Folder? get folder => _folder;

  /// Whether the folder was deleted.
  bool get isGone => _isGone;

  /// Names of the folders that this one is in, from the top.
  List<String> get parentPath => _tree.pathOf(_folder?.parentId);

  /// The folders directly in this one.
  List<Folder> get folders => _tree.childrenOf(folderId);

  /// The items directly in this folder.
  List<ItemSummary> get items => _items;

  bool get isEmpty => folders.isEmpty && _items.isEmpty;

  /// Folders directly in the folder with this [id].
  int subfolderCount(String id) => _tree.childrenOf(id).length;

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
    if (_disposed || _stale) return const Result.ok(null);
    final folder = tree.byId(folderId);
    if (folder == null) {
      _isGone = true;
      notifyListeners();
      return const Result.ok(null);
    }
    final List<ItemSummary> items;
    switch (await _itemRepository.list(folderId)) {
      case Ok(:final value):
        items = value;
      case Error(:final error):
        return Result.error(error);
    }
    if (_disposed || _stale) return const Result.ok(null);

    _tree = tree;
    _folder = folder;
    _items = List.unmodifiable(items);
    selection.setEntries(selectionEntries(folders, _items));
    notifyListeners();
    return const Result.ok(null);
  }

  @override
  void dispose() {
    _disposed = true;
    for (final subscription in _changes) {
      unawaited(subscription.cancel());
    }
    load.dispose();
    selection.dispose();
    super.dispose();
  }
}
