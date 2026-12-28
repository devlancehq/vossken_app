import 'package:freezed_annotation/freezed_annotation.dart';

import '../item/item_field.dart';
import '../item/vault_item.dart';
import 'version_origin.dart';

part 'conflict_comparison.freezed.dart';

/// Both versions of an item, field by field.
@Freezed(toStringOverride: false)
abstract class ConflictComparison with _$ConflictComparison {
  const factory ConflictComparison({
    required VaultItem item,
    required VaultItem copy,

    /// Null when unknown.
    VersionOrigin? itemOrigin,
    VersionOrigin? copyOrigin,

    /// Without what marks the copy's name as one.
    required bool sameName,
    required bool sameFolder,
    required List<FieldComparison> fields,
  }) = _ConflictComparison;
}

/// A field in both versions, or in one of them.
@Freezed(toStringOverride: false)
abstract class FieldComparison with _$FieldComparison {
  const factory FieldComparison({
    /// Null if only the copy has the field.
    ItemField? inItem,

    /// Null if only the item has the field.
    ItemField? inCopy,

    /// Hidden values are compared too.
    required bool same,
  }) = _FieldComparison;

  const FieldComparison._();

  /// The field in either version, for its kind and label.
  ItemField get field => (inItem ?? inCopy)!;
}
