import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/models/item/all_items_entry.dart';
import 'package:vossken_app/domain/models/item/field_draft.dart';
import 'package:vossken_app/domain/models/item/field_kind.dart';
import 'package:vossken_app/domain/models/item/field_part.dart';
import 'package:vossken_app/domain/models/item/field_part_name.dart';
import 'package:vossken_app/domain/models/item/field_value.dart';
import 'package:vossken_app/domain/models/item/item_draft.dart';
import 'package:vossken_app/domain/models/item/item_field.dart';
import 'package:vossken_app/domain/models/item/item_icon.dart';
import 'package:vossken_app/domain/models/item/item_summary.dart';
import 'package:vossken_app/domain/models/item/totp_code.dart';
import 'package:vossken_app/domain/models/item/vault_item.dart';

void main() {
  const secret = 'hunter2';

  test('models never print what they hold', () {
    const part = FieldPart(
      hidden: false,
      revealable: true,
      copyable: true,
      value: secret,
    );
    const field = ItemField(
      id: 'f',
      kind: FieldKind.note,
      label: secret,
      hidden: false,
      readOnly: false,
      unknown: false,
      parts: {FieldPartName.value: part},
      summary: secret,
    );
    const fieldDraft = FieldDraft(
      kind: FieldKind.password,
      label: secret,
      value: FieldValue.text(secret),
    );
    const summary = ItemSummary(
      id: 'i',
      name: secret,
      subtitle: secret,
      unsupported: false,
      rev: 'r',
    );
    for (final model in <Object>[
      part,
      field,
      const VaultItem(
        id: 'i',
        rev: 'r',
        name: secret,
        folderId: null,
        createdAt: null,
        unsupported: false,
        fields: [field],
      ),
      summary,
      const AllItemsEntry(item: summary, folderId: null, folderPath: []),
      fieldDraft,
      const ItemDraft(name: secret, folderId: null, fields: [fieldDraft]),
      const TotpCode(code: secret, remaining: 1),
      const FieldValue.text(secret),
      const FieldValue.key(value: secret),
      const FieldValue.totp(secret: secret),
      const FieldValue.otpAuth(secret),
    ]) {
      expect(
        '$model',
        isNot(contains(secret)),
        reason: '${model.runtimeType}',
      );
    }
  });

  group('ItemDraft.isValid', () {
    bool valid(
      FieldDraft field, {
      bool isNew = false,
      List<String> remove = const [],
    }) => ItemDraft(
      name: 'n',
      folderId: null,
      fields: [field],
      removeReadOnly: remove,
    ).isValid(isNew: isNew);

    const text = FieldDraft(
      kind: FieldKind.text,
      label: '',
      value: FieldValue.text(''),
    );

    test('a value must fit its kind', () {
      expect(valid(text), isTrue);
      expect(valid(text.copyWith(kind: FieldKind.key)), isFalse);
      expect(
        valid(
          text.copyWith(
            id: 'f',
            kind: FieldKind.passkey,
            value: const FieldValue.keep(),
          ),
        ),
        isFalse,
      );
    });

    test('a new field has nothing to keep', () {
      final keep = text.copyWith(value: const FieldValue.keep());
      expect(valid(keep), isFalse);
      expect(valid(keep.copyWith(id: 'f')), isTrue);
      final keepPart = text.copyWith(
        kind: FieldKind.key,
        value: const FieldValue.key(keepParts: {FieldPartName.value}),
      );
      expect(valid(keepPart), isFalse);
      expect(valid(keepPart.copyWith(id: 'f')), isTrue);
    });

    test('read-only fields are removed once, and only from an edit', () {
      expect(valid(text, remove: ['p']), isTrue);
      expect(valid(text, remove: ['p', 'p']), isFalse);
      expect(valid(text, remove: ['p'], isNew: true), isFalse);
    });
  });

  test('the first icon in the order wins', () {
    expect(ItemIcon.forKinds([]), ItemIcon.label);
    expect(ItemIcon.forKinds([FieldKind.androidApp]), ItemIcon.label);
    expect(
      ItemIcon.forKinds([FieldKind.username, FieldKind.password]),
      ItemIcon.password,
    );
  });
}
