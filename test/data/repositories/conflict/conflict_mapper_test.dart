import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/conflict/conflict_mapper.dart';
import 'package:vossken_core/vossken_core.dart';

final _malformed = throwsA(isA<VosskenException>());

Json _summary(String id) => {
  'id': id,
  'name': 'GitHub',
  'subtitle': '',
  'unsupported': false,
  'rev': 'r',
  'icon': 'password',
};

Json _item(String id) => {
  'id': id,
  'rev': 'r',
  'name': 'GitHub',
  'folderId': null,
  'createdAt': '2030-01-01T00:00:00Z',
  'unsupported': false,
  'fields': [
    {
      'id': 'f',
      'kind': 'text',
      'label': 'Text',
      'hidden': false,
      'readOnly': false,
      'unknown': false,
      'parts': <String, Object?>{},
    },
  ],
};

Json _comparison(List<Json> fields) => {
  'item': _item('i'),
  'copy': _item('c'),
  'kept': null,
  'other': null,
  'nameSame': true,
  'folderSame': false,
  'fields': fields,
};

void main() {
  test('reads a conflict, with or without its origins', () {
    final conflicts = conflictsFromJson({
      'conflicts': [
        {
          'item': _summary('i'),
          'copy': _summary('c'),
          'kept': {
            'deviceId': 'd',
            'name': 'Phone',
            'thisDevice': true,
            'at': '2030-01-02T03:04:05.000Z',
          },
          'other': {
            'deviceId': 'e',
            'name': null,
            'thisDevice': false,
            'at': '2030-01-02T03:04:06.000Z',
          },
        },
        {
          'item': _summary('j'),
          'copy': _summary('d'),
          'kept': null,
          'other': null,
        },
      ],
    });
    expect(conflicts.first.copy.id, 'c');
    expect(conflicts.first.itemOrigin!.deviceName, 'Phone');
    expect(conflicts.first.itemOrigin!.at, DateTime.utc(2030, 1, 2, 3, 4, 5));
    expect(conflicts.first.copyOrigin!.deviceName, isNull);
    expect(conflicts.last.itemOrigin, isNull);
  });

  test('pairs the fields of both versions', () {
    final comparison = conflictComparisonFromJson(
      _comparison([
        {'item': 0, 'copy': null, 'same': false},
        {'item': 0, 'copy': 0, 'same': true},
      ]),
    );
    expect(comparison.sameName, isTrue);
    expect(comparison.sameFolder, isFalse);
    expect(comparison.fields.first.inCopy, isNull);
    expect(comparison.fields.last.same, isTrue);
  });

  test('refuses fields that are not there', () {
    for (final field in [
      {'item': 1, 'copy': null, 'same': false},
      {'item': -1, 'copy': 0, 'same': false},
      {'item': null, 'copy': null, 'same': false},
      {'item': 0, 'copy': 0},
    ]) {
      expect(
        () => conflictComparisonFromJson(_comparison([field])),
        _malformed,
      );
    }
  });
}
