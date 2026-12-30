import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/item/item_mapper.dart';
import 'package:vossken_app/domain/models/item/field_draft.dart';
import 'package:vossken_app/domain/models/item/field_kind.dart';
import 'package:vossken_app/domain/models/item/field_part_name.dart';
import 'package:vossken_app/domain/models/item/field_value.dart';
import 'package:vossken_app/domain/models/item/item_draft.dart';
import 'package:vossken_app/domain/models/item/item_icon.dart';
import 'package:vossken_app/domain/models/item/key_encoding.dart';
import 'package:vossken_app/domain/models/item/key_info.dart';
import 'package:vossken_app/domain/models/item/search_result.dart';
import 'package:vossken_app/domain/models/item/totp_algorithm.dart';
import 'package:vossken_app/domain/models/item/totp_info.dart';
import 'package:vossken_core/vossken_core.dart';

final _malformed = throwsA(isA<VosskenException>());

Json _part({bool hidden = false, Object? value, bool empty = false}) => {
  'hidden': hidden,
  'revealable': true,
  'copyable': true,
  'value': ?value,
  if (empty) 'empty': true,
};

Json _field(String kind, Json parts, [Json extra = const {}]) => {
  'id': 'f',
  'kind': kind,
  'label': 'Label',
  'hidden': false,
  'readOnly': false,
  'unknown': false,
  'parts': parts,
  ...extra,
};

Json _item(List<Json> fields) => {
  'id': 'i',
  'rev': 'r',
  'name': 'Bank',
  'folderId': null,
  'createdAt': '2030-01-02T10:00:00Z',
  'unsupported': false,
  'icon': 'key',
  'fields': fields,
};

void main() {
  test('kinds and parts have the names the core uses', () {
    expect(FieldKind.values.map((k) => k.name), [
      'text',
      'username',
      'email',
      'phone',
      'url',
      'date',
      'note',
      'password',
      'pin',
      'walletWords',
      'key',
      'totp',
      'passkey',
      'androidApp',
    ]);
    expect(FieldPartName.values.map((p) => p.name), [
      'value',
      'fileName',
      'secret',
      'issuer',
      'account',
      'rpId',
      'userName',
      'userDisplayName',
      'package',
    ]);
  });

  group('item', () {
    test('visible values and settings', () {
      final item = itemFromJson(
        _item([
          _field(
            'key',
            {
              'value': _part(hidden: true),
              'fileName': _part(value: 'id_ed25519'),
            },
            {
              'summary': 'id_ed25519',
              'info': {'encoding': 'base64', 'size': 411},
            },
          ),
          _field(
            'walletWords',
            {'value': _part(hidden: true)},
            {
              'info': {'words': 12},
            },
          ),
          _field(
            'totp',
            {'secret': _part(hidden: true)},
            {
              'info': {'algorithm': 'SHA256', 'digits': 8, 'period': 60},
            },
          ),
          _field(
            'androidApp',
            {'package': _part(value: 'com.example')},
            {
              'info': {'confirmed': true},
              'readOnly': true,
            },
          ),
          _field(
            'passkey',
            {'rpId': _part(value: 'example.com')},
            {
              'info': {'createdAt': '2030-02-03T04:05:06Z', 'hasPrf': true},
              'readOnly': true,
            },
          ),
          _field('hologram', {}, {'unknown': true, 'readOnly': true}),
        ]),
      );
      expect(item.createdAt, DateTime.utc(2030, 1, 2, 10));
      expect(item.icon, ItemIcon.key);
      final [key, words, totp, app, passkey, unknown] = item.fields;
      expect(key.summary, 'id_ed25519');
      expect(
        key.key,
        const KeyInfo(encoding: KeyEncoding.base64, size: 411),
      );
      expect(key.wordCount, isNull);
      expect(key.parts[FieldPartName.fileName]!.value, 'id_ed25519');
      expect(words.wordCount, 12);
      expect(
        totp.totp,
        const TotpInfo(
          algorithm: TotpAlgorithm.sha256,
          digits: 8,
          period: 60,
        ),
      );
      expect(app.appConfirmed, isTrue);
      expect(passkey.website, 'example.com');
      expect(passkey.passkeyCreatedAt, DateTime.utc(2030, 2, 3, 4, 5, 6));
      expect(passkey.mayProtectData, isTrue);
      expect(app.mayProtectData, isFalse);
      expect(unknown.kind, isNull);
      expect(unknown.unknown, isTrue);
    });

    test('a hidden part never keeps a value', () {
      final item = itemFromJson(
        _item([
          _field('password', {'value': _part(hidden: true, value: 'leak')}),
        ]),
      );
      expect(item.fields.single.parts[FieldPartName.value]!.value, isNull);
    });

    test('a record of a newer version has no date', () {
      final item = itemFromJson({
        ..._item([]),
        'name': '',
        'createdAt': '',
        'unsupported': true,
      });
      expect(item.unsupported, isTrue);
      expect(item.createdAt, isNull);
    });

    test('malformed data is refused', () {
      for (final item in [
        <String, Object?>{'id': 1},
        _item([
          _field('text', {'surprise': _part()}),
        ]),
        _item([
          _field('text', {
            'value': {'hidden': 'no'},
          }),
        ]),
        _item([
          _field('totp', {}, {
            'info': {'algorithm': 'MD5', 'digits': 6, 'period': 30},
          }),
        ]),
      ]) {
        expect(() => itemFromJson(item), _malformed);
      }
    });
  });

  test('list rows', () {
    Json rows(Object? time, Object? icon) => {
      'items': [
        {
          'id': 'i',
          'name': 'n',
          'subtitle': '',
          'unsupported': false,
          'rev': 'r',
          'icon': icon,
          'createdAt': null,
          'modifiedAt': time,
        },
      ],
    };
    final row = itemSummariesFromJson(
      rows('2030-01-02T09:15:02.123456789Z', 'walletWords'),
    ).single;
    expect(row.modifiedAt, DateTime.utc(2030, 1, 2, 9, 15, 2, 123, 456));
    expect(row.createdAt, isNull);
    expect(row.icon, ItemIcon.walletWords);
    expect(
      itemSummariesFromJson(rows(null, null)).single.icon,
      ItemIcon.label,
    );
    for (final time in ['', 'yesterday', '2030-01-02T09:15:02', 5]) {
      expect(() => itemSummariesFromJson(rows(time, null)), _malformed);
    }
    expect(() => itemSummariesFromJson({'items': null}), _malformed);
  });

  test('search results', () {
    Json rows(Object? match) => {
      'items': [
        {
          'id': 'i',
          'name': 'n',
          'subtitle': '',
          'unsupported': false,
          'rev': 'r',
          'icon': null,
          'createdAt': null,
          'modifiedAt': null,
          'match': match,
        },
      ],
    };
    expect(searchResultsFromJson(rows(null)).single.match, isNull);
    final match = searchResultsFromJson(
      rows({'label': 'Notes', 'text': 'my value', 'hidden': false}),
    ).single.match!;
    expect(
      match,
      const FieldMatch(label: 'Notes', text: 'my value', hidden: false),
    );
    expect('$match', isNot(contains('my value')));
    for (final bad in [
      'Notes',
      {'label': 'Notes'},
      {'label': null, 'text': null, 'hidden': true},
      {'label': 'Notes', 'text': 5, 'hidden': true},
    ]) {
      expect(() => searchResultsFromJson(rows(bad)), _malformed);
    }
  });

  test('selection counts have to add up', () {
    Json counts({
      int folders = 1,
      Object? names = const ['Work'],
      int subfolders = 0,
      int items = 2,
      int inside = 1,
    }) => {
      'folders': folders,
      'folderNames': names,
      'subfolders': subfolders,
      'items': items,
      'itemsInside': inside,
    };
    expect(selectionCountsFromJson(counts()).itemsInside, 1);
    for (final bad in [
      counts(folders: 2),
      counts(names: null),
      counts(subfolders: -1),
      counts(inside: 3),
    ]) {
      expect(() => selectionCountsFromJson(bad), _malformed);
    }
  });

  group('draft', () {
    Json field(FieldKind kind, FieldValue value, {bool hidden = false}) {
      final json = itemDraftToJson(
        ItemDraft(
          name: 'n',
          folderId: null,
          fields: [
            FieldDraft(
              id: 'f',
              kind: kind,
              label: 'L',
              value: value,
              hidden: hidden,
            ),
          ],
        ),
      );
      expect(json.keys, ['name', 'folderId', 'fields']);
      return (json['fields']! as List<Json>).single
        ..remove('id')
        ..remove('kind')
        ..remove('label');
    }

    test('hidden is sent only where it is a choice', () {
      const value = FieldValue.text('x');
      expect(field(FieldKind.text, value, hidden: true), {
        'hidden': true,
        'value': 'x',
      });
      expect(field(FieldKind.password, value, hidden: true), {'value': 'x'});
    });

    test('kept values are named, never sent', () {
      expect(field(FieldKind.password, const FieldValue.keep()), {
        'keep': true,
      });
      expect(
        field(
          FieldKind.key,
          const FieldValue.key(
            value: 'ignored',
            encoding: KeyEncoding.base64,
            fileName: 'id_new',
            keepParts: {FieldPartName.value},
          ),
        ),
        {
          'key': {'fileName': 'id_new'},
          'keepParts': ['value'],
        },
      );
    });

    test('settings go with the parts', () {
      expect(
        field(
          FieldKind.totp,
          const FieldValue.totp(
            secret: 'A',
            algorithm: TotpAlgorithm.sha512,
          ),
        ),
        {
          'totp': {
            'secret': 'A',
            'issuer': '',
            'account': '',
            'algorithm': 'SHA512',
            'digits': 6,
            'period': 30,
          },
        },
      );
      expect(
        field(
          FieldKind.key,
          const FieldValue.key(value: 'S0s=', encoding: KeyEncoding.base64),
        ),
        {
          'key': {'value': 'S0s=', 'fileName': '', 'encoding': 'base64'},
        },
      );
    });
  });
}
