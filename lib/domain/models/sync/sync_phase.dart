/// Where sync stands for the vault.
enum SyncPhase {
  /// The vault is locked or its status hasn't been read yet.
  unknown,

  off,

  /// On and not running. The last run may have failed with a problem that a
  /// later run can solve.
  idle,

  syncing,

  /// The server refused this device's login. Waits for the user.
  loginNeeded,

  /// The server's key doesn't match the pin. Waits for the user.
  identityChanged,

  /// Another device signed this one out. Nothing is sent any more.
  signedOut,

  /// The server sent data that doesn't fit this vault. Waits for the user.
  stopped,
}
