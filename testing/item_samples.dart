import 'package:vossken_app/domain/models/item/field_kind.dart';
import 'package:vossken_app/domain/models/item/field_part.dart';
import 'package:vossken_app/domain/models/item/field_part_name.dart';
import 'package:vossken_app/domain/models/item/item_field.dart';
import 'package:vossken_app/domain/models/item/item_icon.dart';
import 'package:vossken_app/domain/models/item/key_encoding.dart';
import 'package:vossken_app/domain/models/item/key_info.dart';
import 'package:vossken_app/domain/models/item/totp_algorithm.dart';
import 'package:vossken_app/domain/models/item/totp_info.dart';
import 'package:vossken_app/domain/models/item/vault_item.dart';

/// Saved items as the core returns them.
abstract final class ItemSamples {
  static VaultItem item(
    List<ItemField> fields, {
    String id = 'item',
    String rev = '1',
    String name = 'Hetzner Cloud API',
    String? folderId,
    bool unsupported = false,
  }) => VaultItem(
    id: id,
    rev: rev,
    name: name,
    folderId: folderId,
    createdAt: null,
    unsupported: unsupported,
    fields: fields,
    icon: ItemIcon.forKinds(fields.map((field) => field.kind).nonNulls),
  );

  static ItemField visible(FieldKind kind, String label, String value) =>
      _field(kind, label, {
        FieldPartName.value: FieldPart(
          hidden: false,
          revealable: true,
          copyable: true,
          value: value,
          empty: value.isEmpty,
        ),
      });

  static ItemField hidden(FieldKind kind, String label) =>
      _field(kind, label, {
        FieldPartName.value: _secret,
      }, hidden: true);

  static ItemField key(
    String label, {
    String fileName = '',
    KeyEncoding encoding = KeyEncoding.text,
  }) => _field(FieldKind.key, label, {
    FieldPartName.value: _secret,
    FieldPartName.fileName: FieldPart(
      hidden: false,
      revealable: true,
      copyable: true,
      value: fileName,
      empty: fileName.isEmpty,
    ),
  }, hidden: true).copyWith(key: KeyInfo(encoding: encoding, size: 411));

  static ItemField words(int count) =>
      _field(FieldKind.walletWords, 'Wallet words', const {
        FieldPartName.value: FieldPart(
          hidden: true,
          revealable: true,
          copyable: false,
        ),
      }, hidden: true).copyWith(wordCount: count);

  static ItemField totp() =>
      _field(FieldKind.totp, '2FA code', const {
        FieldPartName.secret: _secret,
      }, hidden: true).copyWith(
        totp: const TotpInfo(
          algorithm: TotpAlgorithm.sha1,
          digits: 6,
          period: 30,
        ),
      );

  static ItemField passkey() =>
      _field(
        FieldKind.passkey,
        'Passkey',
        const {
          FieldPartName.rpId: FieldPart(
            hidden: false,
            revealable: true,
            copyable: false,
            value: 'github.com',
          ),
          FieldPartName.userName: FieldPart(
            hidden: false,
            revealable: true,
            copyable: false,
            value: 'alice-dev',
          ),
        },
      ).copyWith(
        readOnly: true,
        summary: 'Passkey · github.com',
        passkeyCreatedAt: DateTime.utc(2026, 11, 23, 12),
      );

  static ItemField appLink({bool confirmed = true}) =>
      _field(FieldKind.androidApp, 'Android app', const {
        FieldPartName.package: FieldPart(
          hidden: false,
          revealable: true,
          copyable: true,
          value: 'com.github.android',
        ),
      }).copyWith(readOnly: true, appConfirmed: confirmed);

  static ItemField unknown() =>
      _field(null, '', const {}).copyWith(unknown: true, readOnly: true);

  static const _secret = FieldPart(
    hidden: true,
    revealable: true,
    copyable: true,
  );

  /// The label is also the id.
  static ItemField _field(
    FieldKind? kind,
    String label,
    Map<FieldPartName, FieldPart> parts, {
    bool hidden = false,
  }) => ItemField(
    id: label,
    kind: kind,
    label: label,
    hidden: hidden,
    readOnly: false,
    unknown: false,
    parts: parts,
  );
}
