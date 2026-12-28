/// The error codes libvossken returns, one per kind of failure.
///
/// The library's own name for each code is [wire].
enum VosskenError {
  invalidHandle('INVALID_HANDLE'),
  invalidArgument('INVALID_ARGUMENT'),
  locked('LOCKED'),

  /// Wrong master password or wrong Secret Key. Never tell the user which.
  wrongPassword('WRONG_PASSWORD'),
  tampered('TAMPERED'),
  notFound('NOT_FOUND'),
  ioError('IO_ERROR'),

  /// The record changed since it was read: reload it and try again.
  conflict('CONFLICT'),
  internal('INTERNAL'),

  // Sync.
  serverIdentityChanged('SERVER_IDENTITY_CHANGED'),
  network('NETWORK'),
  serverUnsupported('SERVER_UNSUPPORTED'),
  serverError('SERVER_ERROR'),
  signUpNotAllowed('SIGN_UP_NOT_ALLOWED'),
  quotaExceeded('QUOTA_EXCEEDED'),
  tooManyRequests('TOO_MANY_REQUESTS'),
  loginNeeded('LOGIN_NEEDED'),
  syncOff('SYNC_OFF'),
  signedOut('SIGNED_OUT'),

  // Import from other password managers.
  importFormat('IMPORT_FORMAT'),
  importTooLarge('IMPORT_TOO_LARGE'),
  importChanged('IMPORT_CHANGED'),
  importRestricted('IMPORT_RESTRICTED');

  const VosskenError(this.wire);

  /// The code as libvossken writes it.
  final String wire;

  static final _byWire = {for (final e in values) e.wire: e};

  /// The error for [code]. A code this version doesn't know is [internal].
  static VosskenError fromWire(String code) => _byWire[code] ?? internal;
}

/// A call to libvossken failed.
final class VosskenException implements Exception {
  const VosskenException(this.error, this.message);

  final VosskenError error;

  /// One of the library's fixed texts. It never holds a secret and can be
  /// shown to the user as it is.
  final String message;

  @override
  String toString() => 'VosskenException(${error.wire})';
}

/// libvossken is missing from this build, or it has an ABI these bindings
/// weren't written for. Nothing can be called.
final class LibvosskenUnavailable implements Exception {
  const LibvosskenUnavailable();

  @override
  String toString() => 'LibvosskenUnavailable';
}
