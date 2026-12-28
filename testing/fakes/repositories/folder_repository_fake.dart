import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/folder/folder_repository.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/folder/folder.dart';
import 'package:vossken_app/domain/models/folder/folder_tree.dart';
import 'package:vossken_app/domain/models/folder/record_counts.dart';
import 'package:vossken_app/utils/result.dart';

/// Folders in memory. They don't know the items: set [itemCounts] instead.
class FolderRepositoryFake extends Fake implements FolderRepository {
  FolderRepositoryFake({List<String>? log}) : log = log ?? [];

  final List<String> log;

  /// The next call with this name fails with the error, once.
  final failNext = <String, Exception>{};

  /// Items directly in each folder, by folder id.
  final itemCounts = <String, int>{};
  final _changes = StreamController<void>.broadcast(sync: true);
  final _folders = <String, ({String name, String? parentId, int rev})>{};
  int _lastId = 0;

  static const _notFound = VosskenException(VosskenError.notFound, 'Test');
  static const _invalid = VosskenException(
    VosskenError.invalidArgument,
    'Test',
  );
  static const _conflict = VosskenException(VosskenError.conflict, 'Test');

  @override
  Stream<void> get changes => _changes.stream;

  Result<T> _end<T>(String name, T Function() body, {bool writes = true}) {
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

  void _checkName(String name, String? parentId, {String? except}) {
    final taken = _folders.entries.any(
      (f) =>
          f.key != except &&
          f.value.parentId == parentId &&
          f.value.name.toLowerCase() == name.toLowerCase(),
    );
    if (taken || utf8.encode(name).length > 255) throw _invalid;
  }

  void _checkRev(String id, String rev) {
    final folder = _folders[id];
    if (folder == null) throw _notFound;
    if ('${folder.rev}' != rev) throw _conflict;
  }

  int _allItems(String id) => _folders.entries
      .where((f) => f.value.parentId == id)
      .fold(itemCounts[id] ?? 0, (sum, f) => sum + _allItems(f.key));

  List<Folder> _below(String? parentId, int depth) {
    final children =
        _folders.entries.where((f) => f.value.parentId == parentId).toList()
          ..sort((a, b) => a.value.name.compareTo(b.value.name));
    return [
      for (final MapEntry(key: id, value: folder) in children) ...[
        Folder(
          id: id,
          name: folder.name,
          parentId: parentId,
          depth: depth,
          items: itemCounts[id] ?? 0,
          allItems: _allItems(id),
          rev: '${folder.rev}',
        ),
        ..._below(id, depth + 1),
      ],
    ];
  }

  /// The folders without a call.
  FolderTree get current => FolderTree(folders: _below(null, 0));

  /// Moves a folder as part of a selection.
  void put(String id, String? parentId) {
    final folder = _folders[id]!;
    _checkName(folder.name, parentId, except: id);
    _folders[id] = (
      name: folder.name,
      parentId: parentId,
      rev: folder.rev + 1,
    );
  }

  /// Deletes folders as part of a selection.
  void drop(Set<String> ids) => ids.forEach(_folders.remove);

  @override
  Future<Result<FolderTree>> tree() async => _end(
    'folderTree',
    () => current,
    writes: false,
  );

  @override
  Future<Result<String>> add(String name, String? parentId) async =>
      _end('addFolder', () {
        if (parentId != null && !_folders.containsKey(parentId)) {
          throw _notFound;
        }
        _checkName(name, parentId);
        final id = 'f${++_lastId}';
        _folders[id] = (name: name, parentId: parentId, rev: 1);
        return id;
      });

  @override
  Future<Result<void>> rename(String id, String rev, String name) async =>
      _end('renameFolder', () {
        _checkRev(id, rev);
        final folder = _folders[id]!;
        _checkName(name, folder.parentId, except: id);
        _folders[id] = (
          name: name,
          parentId: folder.parentId,
          rev: folder.rev + 1,
        );
      });

  @override
  Future<Result<void>> move(String id, String rev, String? parentId) async =>
      _end('moveFolder', () {
        _checkRev(id, rev);
        final folder = _folders[id]!;
        _checkName(folder.name, parentId, except: id);
        _folders[id] = (
          name: folder.name,
          parentId: parentId,
          rev: folder.rev + 1,
        );
      });

  List<String> _subtree(String id) => [
    id,
    for (final MapEntry(:key, :value) in _folders.entries.toList())
      if (value.parentId == id) ..._subtree(key),
  ];

  RecordCounts _counts(String id) {
    if (!_folders.containsKey(id)) throw _notFound;
    return RecordCounts(folders: _subtree(id).length, items: _allItems(id));
  }

  @override
  Future<Result<RecordCounts>> stats(String id) async =>
      _end('folderStats', () => _counts(id), writes: false);

  @override
  Future<Result<RecordCounts>> delete(String id) async =>
      _end('deleteFolder', () {
        final counts = _counts(id);
        _subtree(id).forEach(_folders.remove);
        return counts;
      });
}
