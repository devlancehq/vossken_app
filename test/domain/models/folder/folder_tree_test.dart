import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/models/folder/folder.dart';
import 'package:vossken_app/domain/models/folder/folder_tree.dart';
import 'package:vossken_app/domain/models/folder/move_check.dart';

void main() {
  Folder folder(String id, String? parentId, int depth) => Folder(
    id: id,
    name: id.toUpperCase(),
    parentId: parentId,
    depth: depth,
    items: 0,
    allItems: 0,
    rev: 'r',
  );

  final tree = FolderTree(
    folders: [
      folder('a', null, 0),
      folder('b', 'a', 1),
      folder('c', 'b', 2),
      folder('d', null, 0),
    ],
  );

  test('paths, children and subtrees', () {
    expect(tree.pathOf('c'), ['A', 'B', 'C']);
    expect(tree.pathOf(null), isEmpty);
    expect(tree.pathOf('x'), isEmpty);
    expect(tree.childrenOf(null).map((f) => f.id), ['a', 'd']);
    expect(tree.childrenOf('a').map((f) => f.id), ['b']);
    expect(tree.subtreeOf('a'), {'a', 'b', 'c'});
  });

  test('where a folder can go', () {
    expect(tree.canMoveFolder('b', 'd'), MoveCheck.ok);
    expect(tree.canMoveFolder('b', null), MoveCheck.ok);
    expect(tree.canMoveFolder('b', 'a'), MoveCheck.alreadyThere);
    expect(tree.canMoveFolder('a', null), MoveCheck.alreadyThere);
    expect(tree.canMoveFolder('a', 'a'), MoveCheck.intoItself);
    expect(tree.canMoveFolder('a', 'c'), MoveCheck.intoItself);
    expect(tree.canMoveFolder('a', 'x'), MoveCheck.notFound);
    expect(tree.canMoveFolder('x', 'a'), MoveCheck.notFound);
  });

  test('where an item can go', () {
    expect(tree.canMoveItem(null, 'a'), MoveCheck.ok);
    expect(tree.canMoveItem('a', 'a'), MoveCheck.alreadyThere);
    expect(tree.canMoveItem('a', 'x'), MoveCheck.notFound);
  });
}
