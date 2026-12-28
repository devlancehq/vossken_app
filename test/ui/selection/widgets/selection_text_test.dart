import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/models/folder/selection_counts.dart';
import 'package:vossken_app/l10n/l10n.dart';
import 'package:vossken_app/ui/selection/widgets/selection_text.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  SelectionCounts counts({
    List<String> names = const [],
    int subfolders = 0,
    int items = 0,
    int inside = 0,
  }) => SelectionCounts(
    folders: names.length,
    folderNames: names,
    subfolders: subfolders,
    items: items,
    itemsInside: inside,
  );

  const end =
      'on all your devices. You can’t undo this. Older backups may still '
      'contain';

  test('describes a folder with items next to other items', () {
    final c = counts(names: ['Staging'], items: 3, inside: 1);
    expect(
      c.title(l10n, 3),
      'Delete 3 selected and everything inside?',
    );
    expect(
      c.text(l10n),
      'This deletes 1 folder (Staging) and 3 items, 1 of them inside Staging, '
      '$end them.',
    );
    expect(c.lines(l10n), ['1 folder: Staging', '3 items (1 inside Staging)']);
    expect(c.action(l10n), 'Delete 1 folder and 3 items');
  });

  test('describes items only', () {
    final c = counts(items: 2);
    expect(c.title(l10n, 2), 'Delete 2 selected?');
    expect(c.text(l10n), 'This deletes 2 items $end them.');
    expect(c.lines(l10n), ['2 items']);
    expect(counts(items: 1).text(l10n), 'This deletes 1 item $end it.');
  });

  test('describes folders in folders', () {
    final c = counts(
      names: ['Servers', 'Clients'],
      subfolders: 2,
      items: 4,
      inside: 4,
    );
    expect(
      c.text(l10n),
      'This deletes 4 folders (Servers, Clients and 2 inside) and 4 items '
      'inside $end them.',
    );
    expect(c.lines(l10n).last, '4 items (4 inside these folders)');
  });
}
