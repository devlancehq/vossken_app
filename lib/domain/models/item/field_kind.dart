import 'field_part_name.dart';

/// An item has no type of its own: it is a name and a list of fields. A
/// field keeps its kind for life.
enum FieldKind {
  text,
  username,
  email,
  phone,
  url,
  date,
  note,
  password,
  pin,

  /// The recovery words of a crypto wallet, separated by spaces.
  walletWords,

  /// An API key, token or private key, as text or as a file.
  key,
  totp,
  passkey,

  /// An Android app that may use the item's login.
  androidApp;

  /// One value, stored as text.
  bool get isString => switch (this) {
    key || totp || passkey || androidApp => false,
    _ => true,
  };

  /// Hidden whatever the user chose for the field.
  bool get isAlwaysHidden => switch (this) {
    password || pin || walletWords || key || totp => true,
    _ => false,
  };

  /// Whether the user chooses if the value is hidden.
  bool get hasHiddenSwitch => isString && !isAlwaysHidden;

  /// Never added or edited by the user, only removed.
  bool get isReadOnly => this == passkey || this == androidApp;

  Set<FieldPartName> get parts => switch (this) {
    key => const {FieldPartName.value, FieldPartName.fileName},
    totp => const {
      FieldPartName.secret,
      FieldPartName.issuer,
      FieldPartName.account,
    },
    passkey => const {
      FieldPartName.rpId,
      FieldPartName.userName,
      FieldPartName.userDisplayName,
    },
    androidApp => const {FieldPartName.package},
    _ => const {FieldPartName.value},
  };
}
