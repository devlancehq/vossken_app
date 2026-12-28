import 'field_kind.dart';

/// Chosen from an item's field kinds. The first kind in this order that the
/// item has decides.
enum ItemIcon {
  passkey(FieldKind.passkey),
  key(FieldKind.key),
  walletWords(FieldKind.walletWords),
  password(FieldKind.password),
  totp(FieldKind.totp),
  url(FieldKind.url),
  pin(FieldKind.pin),
  email(FieldKind.email),
  phone(FieldKind.phone),
  username(FieldKind.username),
  text(FieldKind.text),
  note(FieldKind.note),
  date(FieldKind.date),

  /// No field with an icon.
  label(null);

  const ItemIcon(this.kind);

  final FieldKind? kind;

  /// The icon an item with these fields gets, for a draft not yet saved.
  static ItemIcon forKinds(Iterable<FieldKind> kinds) {
    final present = kinds.toSet();
    return values.firstWhere(
      (icon) => present.contains(icon.kind),
      orElse: () => label,
    );
  }
}
