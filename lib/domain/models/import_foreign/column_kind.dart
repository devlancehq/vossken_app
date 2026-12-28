/// What a CSV column becomes. Passwords and one-time codes are always hidden.
enum ColumnKind {
  name,
  url,
  username,
  email,
  password,
  totp,
  note,
  text,
  skip,
}
