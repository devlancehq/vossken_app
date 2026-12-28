import 'package:freezed_annotation/freezed_annotation.dart';

import 'folder.dart';
import 'move_check.dart';

part 'folder_tree.freezed.dart';

/// Every folder, depth first and sorted by name.
@freezed
abstract class FolderTree with _$FolderTree {
  const factory FolderTree({required List<Folder> folders}) = _FolderTree;

  const FolderTree._();

  static const empty = FolderTree(folders: []);

  Folder? byId(String? id) {
    for (final folder in folders) {
      if (folder.id == id) return folder;
    }
    return null;
  }

  /// The folders directly in [parentId], or at the top level when it is null.
  List<Folder> childrenOf(String? parentId) => [
    for (final folder in folders)
      if (folder.parentId == parentId) folder,
  ];

  /// Folder names from the top down to [folderId]. Empty at the top level.
  List<String> pathOf(String? folderId) {
    final names = <String>[];
    final seen = <String>{};
    var folder = byId(folderId);
    while (folder != null && seen.add(folder.id)) {
      names.add(folder.name);
      folder = byId(folder.parentId);
    }
    return names.reversed.toList();
  }

  /// [folderId] and every folder below it.
  Set<String> subtreeOf(String folderId) {
    final ids = {folderId};
    // Parents come before their children.
    for (final folder in folders) {
      if (ids.contains(folder.parentId)) ids.add(folder.id);
    }
    return ids;
  }

  /// Whether a folder can be moved into [targetId], or to the top level when
  /// it is null.
  MoveCheck canMoveFolder(String folderId, String? targetId) {
    final folder = byId(folderId);
    if (folder == null) return MoveCheck.notFound;
    if (targetId != null && subtreeOf(folderId).contains(targetId)) {
      return MoveCheck.intoItself;
    }
    return canMoveItem(folder.parentId, targetId);
  }

  /// Whether an item in [currentId] can be moved into [targetId].
  MoveCheck canMoveItem(String? currentId, String? targetId) {
    if (currentId == targetId) return MoveCheck.alreadyThere;
    if (targetId != null && byId(targetId) == null) return MoveCheck.notFound;
    return MoveCheck.ok;
  }
}
