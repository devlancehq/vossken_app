import 'package:vossken_core/vossken_core.dart';

import '../../../domain/models/conflict/conflict_comparison.dart';
import '../../../domain/models/conflict/item_conflict.dart';
import '../../../domain/models/conflict/version_origin.dart';
import '../../../domain/models/item/item_field.dart';
import '../../services/core_json.dart';
import '../item/item_mapper.dart';

List<ItemConflict> conflictsFromJson(Json json) => List.unmodifiable([
  for (final row in list(json['conflicts']).map(map))
    ItemConflict(
      item: itemSummaryFromJson(map(row['item'])),
      copy: itemSummaryFromJson(map(row['copy'])),
      itemOrigin: _origin(row['kept']),
      copyOrigin: _origin(row['other']),
    ),
]);

ConflictComparison conflictComparisonFromJson(Json json) {
  final item = itemFromJson(map(json['item']));
  final copy = itemFromJson(map(json['copy']));
  return ConflictComparison(
    item: item,
    copy: copy,
    itemOrigin: _origin(json['kept']),
    copyOrigin: _origin(json['other']),
    sameName: boolean(json, 'nameSame'),
    sameFolder: boolean(json, 'folderSame'),
    fields: List.unmodifiable([
      for (final row in list(json['fields']).map(map))
        _comparison(row, item.fields, copy.fields),
    ]),
  );
}

FieldComparison _comparison(
  Json json,
  List<ItemField> itemFields,
  List<ItemField> copyFields,
) {
  final inItem = _fieldAt(itemFields, json['item']);
  final inCopy = _fieldAt(copyFields, json['copy']);
  if (inItem == null && inCopy == null) malformed();
  return FieldComparison(
    inItem: inItem,
    inCopy: inCopy,
    same: boolean(json, 'same'),
  );
}

ItemField? _fieldAt(List<ItemField> fields, Object? index) => switch (index) {
  null => null,
  final int i when i >= 0 && i < fields.length => fields[i],
  _ => malformed(),
};

VersionOrigin? _origin(Object? value) {
  if (value == null) return null;
  final json = map(value);
  return VersionOrigin(
    deviceName: optStr(json, 'name'),
    thisDevice: boolean(json, 'thisDevice'),
    at: timeFromJson(json, 'at') ?? malformed(),
  );
}
