import 'package:vossken_app/domain/models/conflict/conflict_comparison.dart';
import 'package:vossken_app/domain/models/conflict/version_origin.dart';
import 'package:vossken_app/domain/models/item/field_kind.dart';
import 'package:vossken_app/domain/models/item/field_part.dart';
import 'package:vossken_app/domain/models/item/field_part_name.dart';
import 'package:vossken_app/domain/models/item/item_field.dart';
import 'package:vossken_app/domain/models/item/vault_item.dart';

/// A field with a visible value, or a hidden one without [value].
ItemField testField(
  String id,
  FieldKind kind,
  String label, [
  String? value,
]) => ItemField(
  id: id,
  kind: kind,
  label: label,
  hidden: value == null,
  readOnly: false,
  unknown: false,
  parts: {
    kind == FieldKind.totp
        ? FieldPartName.secret
        : FieldPartName.value: FieldPart(
      hidden: value == null,
      revealable: true,
      copyable: true,
      value: value,
    ),
  },
);

VaultItem _item(String id, String name, List<ItemField> fields) => VaultItem(
  id: id,
  rev: '1',
  name: name,
  folderId: null,
  createdAt: null,
  unsupported: false,
  fields: fields,
);

/// An item with another password and username on a second device. The IDs are
/// [id] and `[id]-copy`.
ConflictComparison testConflict(
  String id,
  String name, {
  bool knowsOrigins = true,
}) {
  final item = _item(id, name, [
    testField('$id-user', FieldKind.username, 'Username', 'sam'),
    testField('$id-pass', FieldKind.password, 'Password'),
    testField('$id-mail', FieldKind.email, 'Email', 'sam@example.com'),
  ]);
  final copy = _item('$id-copy', '$name (conflict copy)', [
    testField('$id-user2', FieldKind.username, 'Username', 'sam.old'),
    testField('$id-pass2', FieldKind.password, 'Password'),
    testField('$id-mail2', FieldKind.email, 'Email', 'sam@example.com'),
    testField('$id-code2', FieldKind.totp, 'One-time code'),
  ]);
  VersionOrigin origin({required bool thisDevice}) => VersionOrigin(
    deviceName: thisDevice ? 'Phone' : 'MacBook Air',
    thisDevice: thisDevice,
    at: DateTime.utc(2030, 11, 23, 13, thisDevice ? 1 : 2),
  );
  return ConflictComparison(
    item: item,
    copy: copy,
    itemOrigin: knowsOrigins ? origin(thisDevice: false) : null,
    copyOrigin: knowsOrigins ? origin(thisDevice: true) : null,
    sameName: true,
    sameFolder: true,
    fields: [
      for (final (index, field) in item.fields.indexed)
        FieldComparison(
          inItem: field,
          inCopy: copy.fields[index],
          same: field.label == 'Email',
        ),
      FieldComparison(inCopy: copy.fields.last, same: false),
    ],
  );
}
