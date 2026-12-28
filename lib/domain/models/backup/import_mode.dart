/// How a backup goes into the open vault.
enum ImportMode {
  /// Add and update. The newest edit wins and the other one is kept as a copy.
  merge,

  /// The vault's content becomes the backup's.
  replace,
}
