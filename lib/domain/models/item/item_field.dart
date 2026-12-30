import 'package:freezed_annotation/freezed_annotation.dart';

import 'field_kind.dart';
import 'field_part.dart';
import 'field_part_name.dart';
import 'key_encoding.dart';
import 'key_info.dart';
import 'totp_info.dart';

part 'item_field.freezed.dart';

/// A stored field with its visible values. Hidden values are read one part at
/// a time.
@Freezed(toStringOverride: false)
abstract class ItemField with _$ItemField {
  const factory ItemField({
    required String id,

    /// Null for a kind this version doesn't know.
    required FieldKind? kind,
    required String label,
    required bool hidden,
    required bool readOnly,

    /// Written by a newer version, so it can't be shown.
    required bool unknown,
    required Map<FieldPartName, FieldPart> parts,

    /// One safe line for kinds with several parts.
    String? summary,

    /// Only for 2FA fields.
    TotpInfo? totp,

    /// Only for keys.
    KeyInfo? key,

    /// How many words there are. Only for wallet words.
    int? wordCount,

    /// When the passkey was made. Only for passkeys.
    DateTime? passkeyCreatedAt,

    /// The website may have encrypted data with this passkey. Only for passkeys.
    @Default(false) bool mayProtectData,

    /// Only for Android apps: the app's certificate is on record.
    @Default(false) bool appConfirmed,
  }) = _ItemField;

  const ItemField._();

  /// The part that stands for the whole field. Null for a field that only has
  /// a [summary].
  FieldPartName? get mainPartName => switch (kind) {
    null || FieldKind.passkey => null,
    FieldKind.totp => FieldPartName.secret,
    FieldKind.androidApp => FieldPartName.package,
    _ => FieldPartName.value,
  };

  FieldPart? get mainPart => parts[mainPartName];

  /// The website a passkey signs in to.
  String get website => parts[FieldPartName.rpId]?.value ?? '';

  /// Such as alice · example.com. Only for passkeys.
  String get passkeyAccount => [
    parts[FieldPartName.userName]?.value ?? '',
    website,
  ].where((text) => text.isNotEmpty).join(' · ');

  /// The Android app that the login is linked to.
  String get packageName => parts[FieldPartName.package]?.value ?? '';

  /// Whether the field is a key from a file.
  bool get isFile =>
      kind == FieldKind.key &&
      (key?.encoding == KeyEncoding.base64 || fileName != null);

  /// The name of the file a key came from.
  String? get fileName => switch (parts[FieldPartName.fileName]?.value) {
    null || '' => null,
    final name => name,
  };
}
