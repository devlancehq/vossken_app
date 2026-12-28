import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/conflict/conflict_repository.dart';
import '../../../data/repositories/folder/folder_repository.dart';
import '../../../data/repositories/item/item_repository.dart';
import '../../../data/repositories/session/session_repository.dart';
import '../../../data/repositories/sync/sync_repository.dart';
import '../../../domain/models/folder/folder.dart';
import '../../../domain/models/folder/folder_tree.dart';
import '../../../domain/models/item/item_summary.dart';
import '../../../domain/models/sync/sync_notice.dart';
import '../../../domain/models/sync/sync_phase.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';
import '../../selection/view_models/selection.dart';

/// The folders and items of the vault. Loads them again whenever they change.
///
/// Lives as long as the vault is unlocked.
class VaultViewModel extends ChangeNotifier {
  VaultViewModel({
    required this._itemRepository,
    required this._folderRepository,
    required this._conflictRepository,
    required this._sessionRepository,
    required this._syncRepository,
  }) {
    load = Command0(_load);
    lock = Command0(_sessionRepository.lock);
    _changes = [
      _itemRepository.changes.listen((_) => _reload()),
      _folderRepository.changes.listen((_) => _reload()),
      _conflictRepository.changes.listen((_) => _reload()),
    ];
    _syncRepository.addListener(_onSync);
    _onSync();
    unawaited(load.execute());
    unawaited(_countDamaged());
  }

  final ItemRepository _itemRepository;
  final FolderRepository _folderRepository;
  final ConflictRepository _conflictRepository;
  final SessionRepository _sessionRepository;
  final SyncRepository _syncRepository;
  late final List<StreamSubscription<void>> _changes;

  late final Command0<void> load;

  final _folderSelection = Selection();

  /// Of the list of all items on desktop, which fills it itself.
  final allItemsSelection = Selection();

  /// Of the list that is shown.
  Selection get selection =>
      _showsAllItems ? allItemsSelection : _folderSelection;

  /// The router leaves the vault as soon as it is locked.
  late final Command0<void> lock;

  bool _disposed = false;

  /// Something changed while loading.
  bool _stale = false;
  bool _loaded = false;
  String? _wantedFolderId;
  bool _wantsAllItems = false;
  bool _showsAllItems = false;
  FolderTree _tree = FolderTree.empty;
  Folder? _folder;
  List<ItemSummary> _items = const [];
  int _topLevelItems = 0;
  int _damagedCount = 0;
  int _conflictCount = 0;
  SyncNotice? _syncNotice;
  int _newDevices = 0;
  bool _addingItem = false;
  String? _editingItemId;
  String? _openItemId;

  /// What to do once the editor is closed.
  VoidCallback? _afterEditor;

  /// Null stands for the top level.
  final Set<String?> _expandedIds = {null};

  /// False until the lists were read once.
  bool get loaded => _loaded;

  /// Whether all items are listed instead of a folder. Only on desktop.
  bool get showsAllItems => _showsAllItems;

  /// The open folder, or null at the top level.
  Folder? get folder => _folder;

  /// Names of the folders that [folder] is in, from the top.
  List<String> get parentPath => _tree.pathOf(_folder?.parentId);

  /// The folders directly in [folder].
  List<Folder> get folders => _tree.childrenOf(_folder?.id);

  /// The items directly in [folder].
  List<ItemSummary> get items => _items;

  /// Items in the whole vault.
  int get totalItems => _tree
      .childrenOf(null)
      .fold(_topLevelItems, (sum, folder) => sum + folder.allItems);

  /// No items and no folders in the whole vault.
  bool get isEmpty => _loaded && _tree.folders.isEmpty && totalItems == 0;

  /// Folders directly in the folder with this [id].
  int subfolderCount(String? id) => _tree.childrenOf(id).length;

  /// How many folders [folder] is in.
  int parentCount(Folder folder) => _tree.pathOf(folder.parentId).length;

  /// The folders of the tree whose parents are all expanded.
  List<Folder> get visibleFolders {
    final visibleIds = <String?>{null};
    return [
      for (final folder in _tree.folders)
        if (visibleIds.contains(folder.parentId) &&
            _expandedIds.contains(folder.parentId) &&
            visibleIds.add(folder.id))
          folder,
    ];
  }

  bool isExpanded(String? id) => _expandedIds.contains(id);

  void toggleExpanded(String? id) {
    if (!_expandedIds.remove(id)) _expandedIds.add(id);
    notifyListeners();
  }

  /// Opens a folder, or the top level when [id] is null. Closes the item.
  void openFolder(String? id) {
    selection.stop();
    closeItem();
    _wantsAllItems = false;
    _wantedFolderId = id;
    var parentId = _tree.byId(id)?.parentId;
    while (parentId != null) {
      _expandedIds.add(parentId);
      parentId = _tree.byId(parentId)?.parentId;
    }
    if (id != null) _expandedIds.add(null);
    _reload();
  }

  /// Lists all items instead of a folder. Closes the item.
  void openAllItems() {
    selection.stop();
    closeItem();
    _wantsAllItems = true;
    _wantedFolderId = null;
    _reload();
  }

  /// Whether a new item is being filled in next to the lists. Only where there
  /// is room for both.
  bool get addingItem => _addingItem;

  /// The saved item that is being changed next to the lists.
  String? get editingItemId => _editingItemId;

  /// Whether a new or a saved item is open for changes.
  bool get isEditing => _addingItem || _editingItemId != null;

  /// Does nothing while another item is open for changes.
  void startNewItem() {
    if (!isEditing) _setEditor(adding: true);
  }

  /// Does nothing while another item is open for changes.
  void startEditItem(String id) {
    if (!isEditing) _setEditor(editingId: id);
  }

  void closeEditor() {
    if (!isEditing) return;
    final next = _afterEditor;
    _afterEditor = null;
    _setEditor();
    next?.call();
  }

  /// Whether another item was opened while the editor is open. Then the
  /// editor has to be closed with [closeEditor] or kept with [keepEditor].
  bool get wantsToLeaveEditor => _afterEditor != null;

  void keepEditor() => _afterEditor = null;

  /// Opens an item from any list, unless the editor stays open.
  void openListedItem(String id) => _leaveEditor(() => openItem(id));

  /// Opens an item together with the folder it is in, unless the editor stays
  /// open.
  void openItemIn(String? folderId, String id) => _leaveEditor(() {
    openFolder(folderId);
    openItem(id);
  });

  void _leaveEditor(VoidCallback next) {
    if (!isEditing) return next();
    _afterEditor = next;
    notifyListeners();
  }

  void _setEditor({bool adding = false, String? editingId}) {
    selection.stop();
    _addingItem = adding;
    _editingItemId = editingId;
    notifyListeners();
  }

  /// The item whose details are shown next to the lists. Only where there is
  /// room for both.
  String? get openItemId => _openItemId;

  /// The list entry of the open item.
  ItemSummary? get openItemSummary {
    for (final item in _items) {
      if (item.id == _openItemId) return item;
    }
    return null;
  }

  void openItem(String id) {
    selection.stop();
    _setOpenItem(id);
  }

  void closeItem() => _setOpenItem(null);

  void _setOpenItem(String? id) {
    if (_openItemId == id) return;
    _openItemId = id;
    notifyListeners();
  }

  /// Records that can't be opened. 0 once the user has seen the notice.
  int get damagedCount => _damagedCount;

  void dismissDamaged() {
    _damagedCount = 0;
    notifyListeners();
  }

  /// Items that were changed in two places. The user has to choose what to
  /// keep of them.
  int get conflictCount => _conflictCount;

  SyncNotice? get syncNotice => _syncNotice;

  /// How many devices [SyncNotice.newDevices] is about.
  int get newDevices => _newDevices;

  /// Whether there is something to say above the lists.
  bool get hasNotice =>
      _damagedCount > 0 || _conflictCount > 0 || _syncNotice != null;

  /// The user has seen that devices joined.
  void dismissNewDevices() => unawaited(_syncRepository.acknowledgeDevices());

  void _onSync() {
    final newDevices = _syncRepository.status.newDevices;
    final notice = switch (_syncRepository.phase) {
      SyncPhase.loginNeeded => SyncNotice.loginNeeded,
      SyncPhase.signedOut => SyncNotice.signedOut,
      SyncPhase.identityChanged => SyncNotice.identityChanged,
      SyncPhase.idle ||
      SyncPhase.syncing when newDevices > 0 => SyncNotice.newDevices,
      _ => null,
    };
    if (notice == _syncNotice && newDevices == _newDevices) return;
    _syncNotice = notice;
    _newDevices = newDevices;
    notifyListeners();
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
      result = await _read(_wantedFolderId);
    } while (_stale && !_disposed);
    return result;
  }

  Future<Result<void>> _read(String? folderId) async {
    final FolderTree tree;
    switch (await _folderRepository.tree()) {
      case Ok(:final value):
        tree = value;
      case Error(:final error):
        return Result.error(error);
    }
    // If the folder was deleted, the closest one around it that is left.
    var folder = tree.byId(folderId);
    var lostId = folder == null ? folderId : null;
    while (folder == null && lostId != null) {
      lostId = _tree.byId(lostId)?.parentId;
      folder = tree.byId(lostId);
    }
    final List<ItemSummary> topLevel;
    switch (await _itemRepository.list(null)) {
      case Ok(:final value):
        topLevel = value;
      case Error(:final error):
        return Result.error(error);
    }
    var items = topLevel;
    if (folder != null) {
      switch (await _itemRepository.list(folder.id)) {
        case Ok(:final value):
          items = value;
        case Error(:final error):
          return Result.error(error);
      }
    }
    final conflicts = await _conflictRepository.list();
    if (_disposed || _stale) return const Result.ok(null);

    // The lists are of use without the notice.
    if (conflicts case Ok(:final value)) _conflictCount = value.length;
    _tree = tree;
    _folder = folder;
    _showsAllItems = _wantsAllItems;
    _wantedFolderId = folder?.id;
    _items = List.unmodifiable(items);
    _folderSelection.setEntries(selectionEntries(folders, _items));
    _topLevelItems = topLevel.length;
    _loaded = true;
    notifyListeners();
    return const Result.ok(null);
  }

  Future<void> _countDamaged() async {
    final result = await _sessionRepository.damagedIds();
    if (_disposed) return;
    if (result case Ok(:final value) when value.isNotEmpty) {
      _damagedCount = value.length;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _syncRepository.removeListener(_onSync);
    for (final subscription in _changes) {
      unawaited(subscription.cancel());
    }
    load.dispose();
    _folderSelection.dispose();
    allItemsSelection.dispose();
    lock.dispose();
    super.dispose();
  }
}
