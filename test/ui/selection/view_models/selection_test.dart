import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/ui/selection/view_models/selection.dart';

void main() {
  SelectionEntry entry(
    String id, {
    bool isFolder = false,
    bool canMove = true,
  }) => (id: id, isFolder: isFolder, canMove: canMove);

  late Selection selection;

  setUp(() {
    selection = Selection()
      ..setEntries([
        entry('f', isFolder: true),
        entry('a'),
        entry('b'),
        entry('c', canMove: false),
      ]);
    addTearDown(selection.dispose);
  });

  test('stays active without entries after start', () {
    selection.start();
    expect(selection.isActive, isTrue);
    expect(selection.canMove, isFalse);
    selection
      ..toggle('a')
      ..toggle('a');
    expect(selection.isActive, isTrue);
    selection.stop();
    expect(selection.isActive, isFalse);
  });

  test('ends with the last entry when it was not started', () {
    selection.toggle('a');
    expect(selection.isActive, isTrue);
    selection.toggle('a');
    expect(selection.isActive, isFalse);
  });

  test('counts folders and items', () {
    selection.selectAll();
    expect(selection.count, 4);
    expect(selection.folderCount, 1);
    expect(selection.itemCount, 3);
    expect(selection.hasAll, isTrue);
    selection.toggleAll();
    expect(selection.count, 0);
  });

  test('can only move what can be changed', () {
    selection.toggle('a');
    expect(selection.canMove, isTrue);
    selection.toggle('c');
    expect(selection.canMove, isFalse);
  });

  test('begins with the open entry', () {
    selection.toggle('b', openId: 'a');
    expect(selection.ids, {'a', 'b'});
    selection
      ..stop()
      ..toggle('b', openId: 'elsewhere');
    expect(selection.ids, {'b'});
    selection
      ..stop()
      ..toggle('b', openId: 'b');
    expect(selection.ids, {'b'});
  });

  test('selects a range in both directions', () {
    selection.extendTo('b', openId: 'f');
    expect(selection.ids, {'f', 'a', 'b'});
    selection
      ..stop()
      ..toggle('b')
      ..extendTo('f');
    expect(selection.ids, {'f', 'a', 'b'});
    selection.extendTo('c');
    expect(selection.ids, {'b', 'c'});
    selection
      ..stop()
      ..extendTo('a');
    expect(selection.ids, {'a'});
  });

  test('a right click keeps the selection it is on', () {
    selection
      ..toggle('a')
      ..toggle('b')
      ..include('a');
    expect(selection.ids, {'a', 'b'});
    selection.include('c');
    expect(selection.ids, {'c'});
  });

  test('forgets entries that are gone', () {
    selection
      ..start('a')
      ..toggle('b');
    var changes = 0;
    selection
      ..addListener(() => changes++)
      ..setEntries([entry('b'), entry('d')]);
    expect(selection.ids, {'b'});
    expect(changes, 1);
    selection.setEntries([entry('b')]);
    expect(changes, 1);
    selection.setEntries(const []);
    expect(selection.isActive, isFalse);
  });
}
