import 'package:freezed_annotation/freezed_annotation.dart';

import 'item_field.dart';
import 'item_icon.dart';

part 'vault_item.freezed.dart';

/// An item with its visible values.
@Freezed(toStringOverride: false)
abstract class VaultItem with _$VaultItem {
  const factory VaultItem({
    required String id,

    /// Goes back with an edit, a move or a delete. If the item has changed
    /// since, nothing is written.
    required String rev,
    required String name,

    /// Null at the top level.
    required String? folderId,

    /// Null when unknown.
    required DateTime? createdAt,

    /// Written by a newer version: name and fields are empty. It can still be
    /// deleted.
    required bool unsupported,

    /// In display order.
    required List<ItemField> fields,

    /// The item this one is a conflict copy of.
    String? conflictOf,
    @Default(ItemIcon.label) ItemIcon icon,
  }) = _VaultItem;

  const VaultItem._();

  ItemField? field(String id) {
    for (final field in fields) {
      if (field.id == id) return field;
    }
    return null;
  }
}
