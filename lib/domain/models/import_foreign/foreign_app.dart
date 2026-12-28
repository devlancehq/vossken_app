/// The app an export comes from.
enum ForeignApp {
  brave,
  chrome,
  edge,
  firefox,
  safari,
  apple,
  bitwarden,
  google,

  /// Any other app's CSV file. The user says what each column is.
  generic,
}
