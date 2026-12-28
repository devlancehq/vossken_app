import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/auto_lock/auto_lock_repository.dart';
import '../../../data/repositories/folder/folder_repository.dart';
import '../../../data/repositories/item/item_repository.dart';
import '../../../domain/models/folder/folder.dart';
import '../../../domain/models/folder/folder_tree.dart';
import '../../../domain/models/item/all_items_entry.dart';
import '../../../domain/models/item/item_sort.dart';
import '../../../domain/models/item/search_result.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// An item that was found, where it is, and the field that matched if the name
/// alone doesn't.
typedef FoundItem = ({AllItemsEntry entry, FieldMatch? match});

/// Finds folders by name, and items by name, label and visible value. Searches
/// again whenever something changes.
class SearchViewModel extends ChangeNotifier {
  SearchViewModel({
    this.folderId,
    required this._itemRepository,
    required this._folderRepository,
    required this._autoLockRepository,
  }) {
    search = Command0(_search);
    _changes = [
      _itemRepository.changes.listen((_) => _reload()),
      _folderRepository.changes.listen((_) => _reload()),
    ];
    unawaited(search.execute());
  }

  /// The folder that the search was opened in, if any.
  final String? folderId;
  final ItemRepository _itemRepository;
  final FolderRepository _folderRepository;
  final AutoLockRepository _autoLockRepository;
  late final List<StreamSubscription<void>> _changes;

  late final Command0<void> search;

  bool _disposed = false;

  /// Something changed while searching.
  bool _stale = false;

  /// The folders and places of items have to be read again.
  bool _placesStale = true;
  FolderTree _tree = FolderTree.empty;
  Map<String, AllItemsEntry> _entries = const {};
  String _query = '';
  late bool _inFolder = folderId != null;
  String _searchedQuery = '';
  List<Folder> _folders = const [];
  List<FoundItem> _items = const [];

  /// What the results are for, without spaces around it. Empty when there was
  /// nothing to search for.
  String get searchedQuery => _searchedQuery;

  bool get isBlank => _query.trim().isEmpty;

  List<Folder> get folders => _folders;
  List<FoundItem> get items => _items;
  bool get hasResults => _folders.isNotEmpty || _items.isNotEmpty;

  /// The folder that the search can be limited to. Null if there is none.
  Folder? get folder => _tree.byId(folderId);

  /// Whether only [folder] and the folders in it are searched.
  bool get inFolder => _inFolder;

  /// Names of the folders that [folder] is in, from the top.
  List<String> parentPathOf(Folder folder) => _tree.pathOf(folder.parentId);

  /// Folders directly in the folder with this [id].
  int subfolderCount(String id) => _tree.childrenOf(id).length;

  void setQuery(String query) {
    if (query == _query) return;
    _autoLockRepository.activity();
    _query = query;
    notifyListeners();
    _searchAgain();
  }

  void setInFolder(bool value) {
    if (value == _inFolder) return;
    _inFolder = value;
    notifyListeners();
    _searchAgain();
  }

  void _reload() {
    _placesStale = true;
    _searchAgain();
  }

  void _searchAgain() {
    if (search.running) {
      _stale = true;
    } else {
      unawaited(search.execute());
    }
  }

  Future<Result<void>> _search() async {
    Result<void> result;
    do {
      _stale = false;
      result = await _read(_query.trim());
    } while (_stale && !_disposed);
    return result;
  }

  Future<Result<void>> _read(String query) async {
    if (_placesStale) {
      _placesStale = false;
      final result = await _readPlaces();
      if (result is Error<void>) {
        _placesStale = true;
        return result;
      }
    }
    if (_disposed || _stale) return const Result.ok(null);
    final result = await _itemRepository.search(query);
    if (_disposed || _stale) return const Result.ok(null);
    switch (result) {
      case Ok(:final value):
        final folder = _inFolder ? this.folder : null;
        final ids = folder == null ? null : _tree.subtreeOf(folder.id);
        _items = List.unmodifiable([
          for (final result in value)
            if (_entries[result.item.id] case final entry?
                when ids == null || ids.contains(entry.folderId))
              (entry: entry, match: result.match),
        ]);
        _folders = List.unmodifiable([
          for (final other in _foldersNamed(query))
            if (ids == null || other != folder && ids.contains(other.id))
              other,
        ]);
        _searchedQuery = query;
        notifyListeners();
        return const Result.ok(null);
      case Error(:final error):
        return Result.error(error);
    }
  }

  Future<Result<void>> _readPlaces() async {
    final FolderTree tree;
    switch (await _folderRepository.tree()) {
      case Ok(:final value):
        tree = value;
      case Error(:final error):
        return Result.error(error);
    }
    switch (await _itemRepository.listAll(ItemSort.name)) {
      case Ok(:final value):
        if (_disposed) return const Result.ok(null);
        _entries = {for (final entry in value) entry.item.id: entry};
      case Error(:final error):
        return Result.error(error);
    }
    _tree = tree;
    notifyListeners();
    return const Result.ok(null);
  }

  /// As with items, every word has to be somewhere in the name.
  Iterable<Folder> _foldersNamed(String query) {
    final words = query.toLowerCase().split(RegExp(r'\s+'));
    if (query.isEmpty) return const [];
    return _tree.folders.where((folder) {
      final name = folder.name.toLowerCase();
      return words.every(name.contains);
    });
  }

  @override
  void dispose() {
    _disposed = true;
    for (final subscription in _changes) {
      unawaited(subscription.cancel());
    }
    search.dispose();
    super.dispose();
  }
}
