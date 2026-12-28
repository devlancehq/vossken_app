import 'package:freezed_annotation/freezed_annotation.dart';

import 'field_draft.dart';
import 'field_value.dart';
import 'vault_item.dart';

part 'item_draft.freezed.dart';

/// What a new or edited item saves.
///
/// Read-only fields are never part of [fields]: they stay as they are unless
/// [removeReadOnly] lists them.
@Freezed(toStringOverride: false)
abstract class ItemDraft with _$ItemDraft {
  const factory ItemDraft({
    required String name,

    /// Null at the top level.
    required String? folderId,

    /// In display order.
    required List<FieldDraft> fields,

    /// Ids of read-only fields to remove, such as passkeys. Only for an edit.
    @Default([]) List<String> removeReadOnly,
  }) = _ItemDraft;

  const ItemDraft._();

  /// Takes read-only fields out of [item] and keeps everything else.
  static ItemDraft removing(VaultItem item, List<String> readOnlyIds) =>
      ItemDraft(
        name: item.name,
        folderId: item.folderId,
        fields: [
          for (final field in item.fields)
            if (field.kind case final kind?
                when !field.readOnly && !field.unknown)
              FieldDraft(
                id: field.id,
                kind: kind,
                label: field.label,
                hidden: kind.hasHiddenSwitch && field.hidden,
                value: const FieldValue.keep(),
              ),
        ],
        removeReadOnly: readOnlyIds,
      );

  bool isValid({required bool isNew}) =>
      fields.every(
        (f) => f.value.fits(f.kind) && (f.id != null || !_keeps(f.value)),
      ) &&
      (!isNew || removeReadOnly.isEmpty) &&
      removeReadOnly.toSet().length == removeReadOnly.length;

  static bool _keeps(FieldValue value) => switch (value) {
    KeepValue() => true,
    TextValue() || OtpAuthValue() => false,
    KeyValue(:final keepParts) ||
    TotpValue(:final keepParts) => keepParts.isNotEmpty,
  };
}
