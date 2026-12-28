import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/folder/folder_repository.dart';
import '../../../data/repositories/item/item_repository.dart';
import '../../../data/repositories/settings/settings_repository.dart';
import '../../../domain/models/item/all_items_entry.dart';
import '../../../domain/models/item/item_sort.dart';
import '../../../domain/models/item/item_summary.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';
import '../../selection/view_models/selection.dart';

/// Every item of the vault in one list. Loads it again whenever something
/// changes. The order is a setting, so it is still there next time.
class AllItemsViewModel extends ChangeNotifier {
  AllItemsViewModel({
    required this._itemRepository,
    required this._folderRepository,
    required this._settingsRepository,
    Selection? selection,
  }) : _ownsSelection = selection == null,
       selection = selection ?? Selection() {
    load = Command0(_load);
    _sort = _settingsRepository.settings.itemSort;
    _settingsRepository.addListener(_onSettings);
    _changes = [
      _itemRepository.changes.listen((_) => _reload()),
      _folderRepository.changes.listen((_) => _reload()),
    ];
    unawaited(load.execute());
  }

  final ItemRepository _itemRepository;
  final FolderRepository _folderRepository;
  final SettingsRepository _settingsRepository;
  late final List<StreamSubscription<void>> _changes;

  late final Command0<void> load;

  /// Belongs to someone else if it was passed in.
  final Selection selection;
  final bool _ownsSelection;

  bool _disposed = false;

  /// Something changed while loading.
  bool _stale = false;
  bool _loaded = false;
  late ItemSort _sort;
  List<AllItemsEntry> _entries = const [];

  /// False until the list was read once.
  bool get loaded => _loaded;

  ItemSort get sort => _sort;

  List<AllItemsEntry> get entries => _entries;

  /// The list entry of the item with this [id].
  ItemSummary? summaryOf(String id) {
    for (final entry in _entries) {
      if (entry.item.id == id) return entry.item;
    }
    return null;
  }

  /// Applies even if it can't be saved.
  Future<void> setSort(ItemSort sort) async {
    if (sort != _sort) await _settingsRepository.setItemSort(sort);
  }

  void _onSettings() {
    final sort = _settingsRepository.settings.itemSort;
    if (sort == _sort) return;
    _sort = sort;
    notifyListeners();
    _reload();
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
    final result = await _itemRepository.listAll(_sort);
    if (_disposed || _stale) return const Result.ok(null);
    switch (result) {
      case Ok(:final value):
        _entries = List.unmodifiable(value);
        selection.setEntries(
          selectionEntries(const [], _entries.map((entry) => entry.item)),
        );
        _loaded = true;
        notifyListeners();
        return const Result.ok(null);
      case Error(:final error):
        return Result.error(error);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _settingsRepository.removeListener(_onSettings);
    for (final subscription in _changes) {
      unawaited(subscription.cancel());
    }
    load.dispose();
    if (_ownsSelection) selection.dispose();
    super.dispose();
  }
}
