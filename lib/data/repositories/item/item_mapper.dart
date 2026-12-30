import 'dart:convert';
import 'dart:typed_data';

import 'package:vossken_core/vossken_core.dart';

import '../../../domain/models/folder/selection_counts.dart';
import '../../../domain/models/item/duplicate_result.dart';
import '../../../domain/models/item/field_draft.dart';
import '../../../domain/models/item/field_kind.dart';
import '../../../domain/models/item/field_part.dart';
import '../../../domain/models/item/field_part_name.dart';
import '../../../domain/models/item/field_value.dart';
import '../../../domain/models/item/item_draft.dart';
import '../../../domain/models/item/item_field.dart';
import '../../../domain/models/item/item_icon.dart';
import '../../../domain/models/item/item_summary.dart';
import '../../../domain/models/item/key_encoding.dart';
import '../../../domain/models/item/key_info.dart';
import '../../../domain/models/item/search_result.dart';
import '../../../domain/models/item/totp_algorithm.dart';
import '../../../domain/models/item/totp_code.dart';
import '../../../domain/models/item/totp_info.dart';
import '../../../domain/models/item/vault_item.dart';
import '../../services/core_json.dart';

// The core names kinds, parts and icons exactly as the enums do.
final _kinds = FieldKind.values.asNameMap();
final _partNames = FieldPartName.values.asNameMap();
final _encodings = KeyEncoding.values.asNameMap();
final _icons = ItemIcon.values.asNameMap();
final _algorithms = {
  for (final a in TotpAlgorithm.values) _algorithmName(a): a,
};

String _algorithmName(TotpAlgorithm algorithm) => algorithm.name.toUpperCase();

VaultItem itemFromJson(Json json) => VaultItem(
  id: str(json, 'id'),
  rev: str(json, 'rev'),
  name: str(json, 'name'),
  folderId: optStr(json, 'folderId'),
  createdAt: DateTime.tryParse(str(json, 'createdAt')),
  unsupported: boolean(json, 'unsupported'),
  fields: List.unmodifiable([
    for (final field in list(json['fields'])) _field(map(field)),
  ]),
  conflictOf: optStr(json, 'conflictOf'),
  icon: _icon(json),
);

ItemIcon _icon(Json json) => _icons[optStr(json, 'icon')] ?? ItemIcon.label;

ItemField _field(Json json) {
  final kind = _kinds[str(json, 'kind')];
  final info = json['info'];
  return ItemField(
    id: str(json, 'id'),
    kind: kind,
    label: str(json, 'label'),
    hidden: boolean(json, 'hidden'),
    readOnly: boolean(json, 'readOnly'),
    unknown: boolean(json, 'unknown'),
    parts: Map.unmodifiable({
      for (final MapEntry(:key, :value) in map(json['parts']).entries)
        _partNames[key] ?? malformed(): _part(map(value)),
    }),
    summary: optStr(json, 'summary'),
    totp: kind == FieldKind.totp && info != null ? _totpInfo(map(info)) : null,
    key: kind == FieldKind.key && info != null ? _keyInfo(map(info)) : null,
    wordCount: kind == FieldKind.walletWords && info != null
        ? integer(map(info), 'words')
        : null,
    passkeyCreatedAt: kind == FieldKind.passkey && info != null
        ? DateTime.tryParse(str(map(info), 'createdAt'))
        : null,
    mayProtectData:
        kind == FieldKind.passkey &&
        info != null &&
        boolean(map(info), 'hasPrf'),
    appConfirmed:
        kind == FieldKind.androidApp &&
        info != null &&
        boolean(map(info), 'confirmed'),
  );
}

FieldPart _part(Json json) {
  final hidden = boolean(json, 'hidden');
  final value = optStr(json, 'value');
  return FieldPart(
    hidden: hidden,
    revealable: boolean(json, 'revealable'),
    copyable: boolean(json, 'copyable'),
    value: hidden ? null : value,
    empty: optBool(json, 'empty'),
  );
}

TotpInfo _totpInfo(Json json) => TotpInfo(
  algorithm: _algorithms[str(json, 'algorithm')] ?? malformed(),
  digits: integer(json, 'digits'),
  period: integer(json, 'period'),
);

KeyInfo _keyInfo(Json json) => KeyInfo(
  encoding: _encodings[str(json, 'encoding')] ?? malformed(),
  size: integer(json, 'size'),
);

String itemIdFromJson(Json json) => str(json, 'id');

String valueFromJson(Json json) => str(json, 'value');

TotpCode totpCodeFromJson(Json json) => TotpCode(
  code: str(json, 'code'),
  remaining: integer(json, 'remaining'),
);

DuplicateResult duplicateResultFromJson(Json json) => DuplicateResult(
  id: str(json, 'id'),
  skippedPasskeys: integer(json, 'skippedPasskeys'),
  skippedUnknown: integer(json, 'skippedUnknown'),
);

List<ItemSummary> itemSummariesFromJson(Json json) => List.unmodifiable([
  for (final row in list(json['items'])) itemSummaryFromJson(map(row)),
]);

ItemSummary itemSummaryFromJson(Json json) => ItemSummary(
  id: str(json, 'id'),
  name: str(json, 'name'),
  subtitle: str(json, 'subtitle'),
  unsupported: boolean(json, 'unsupported'),
  rev: str(json, 'rev'),
  createdAt: timeFromJson(json, 'createdAt'),
  modifiedAt: timeFromJson(json, 'modifiedAt'),
  icon: _icon(json),
);

List<SearchResult> searchResultsFromJson(Json json) => List.unmodifiable([
  for (final row in list(json['items']).map(map))
    SearchResult(
      item: itemSummaryFromJson(row),
      match: switch (row['match']) {
        null => null,
        final match => _match(map(match)),
      },
    ),
]);

FieldMatch _match(Json json) => FieldMatch(
  label: str(json, 'label'),
  text: optStr(json, 'text'),
  hidden: boolean(json, 'hidden'),
);

/// Null when the key is missing.
DateTime? timeFromJson(Json json, String key) {
  final text = optStr(json, key);
  if (text == null) return null;
  final time = DateTime.tryParse(text);
  return time != null && time.isUtc ? time : malformed();
}

/// The user decides on a delete by these numbers, so they have to add up.
SelectionCounts selectionCountsFromJson(Json json) {
  final counts = SelectionCounts(
    folders: integer(json, 'folders'),
    folderNames: strings(json['folderNames']),
    subfolders: integer(json, 'subfolders'),
    items: integer(json, 'items'),
    itemsInside: integer(json, 'itemsInside'),
  );
  final consistent =
      counts.folderNames.length == counts.folders &&
      counts.subfolders >= 0 &&
      counts.itemsInside >= 0 &&
      counts.itemsInside <= counts.items;
  return consistent ? counts : malformed();
}

/// Encodes straight to bytes, so that no string holds every value.
Uint8List itemDraftToBytes(ItemDraft draft) {
  final bytes = JsonUtf8Encoder().convert(itemDraftToJson(draft));
  if (bytes is Uint8List) return bytes;
  final copy = Uint8List.fromList(bytes);
  bytes.fillRange(0, bytes.length, 0);
  return copy;
}

Json itemDraftToJson(ItemDraft draft) => {
  'name': draft.name,
  'folderId': draft.folderId,
  'fields': [for (final field in draft.fields) _fieldToJson(field)],
  if (draft.removeReadOnly.isNotEmpty) 'removeReadOnly': draft.removeReadOnly,
};

Json _fieldToJson(FieldDraft field) => {
  'id': ?field.id,
  'kind': field.kind.name,
  'label': field.label,
  if (field.kind.hasHiddenSwitch && field.hidden) 'hidden': true,
  ...switch (field.value) {
    KeepValue() => {'keep': true},
    TextValue(:final text) => {'value': text},
    OtpAuthValue(:final uri) => {'otpauth': uri},
    final KeyValue v => _parts(
      'key',
      keep: v.keepParts,
      parts: {
        FieldPartName.value: v.value,
        FieldPartName.fileName: v.fileName,
      },
      settings: {
        if (!v.keepParts.contains(FieldPartName.value))
          'encoding': v.encoding.name,
      },
    ),
    final TotpValue v => _parts(
      'totp',
      keep: v.keepParts,
      parts: {
        FieldPartName.secret: v.secret,
        FieldPartName.issuer: v.issuer,
        FieldPartName.account: v.account,
      },
      settings: {
        'algorithm': _algorithmName(v.algorithm),
        'digits': v.digits,
        'period': v.period,
      },
    ),
  },
};

/// A value with several parts. Kept parts are named, never sent.
Json _parts(
  String key, {
  required Set<FieldPartName> keep,
  required Map<FieldPartName, String> parts,
  Json settings = const {},
}) => {
  key: {
    for (final MapEntry(key: part, :value) in parts.entries)
      if (!keep.contains(part)) part.name: value,
    ...settings,
  },
  if (keep.isNotEmpty) 'keepParts': [for (final part in keep) part.name],
};
