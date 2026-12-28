/// What the user should know about sync without opening its page.
enum SyncNotice {
  /// The server refused this device's login.
  loginNeeded,

  /// Another device signed this one out.
  signedOut,

  /// The server's key doesn't match the pin.
  identityChanged,

  /// Devices joined that the user hasn't seen yet.
  newDevices,
}
