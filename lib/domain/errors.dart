export 'package:vossken_core/vossken_core.dart'
    show LibvosskenUnavailable, VosskenError, VosskenException;

/// Failures that don't come from the core. The UI turns each into its text.
enum AppError {
  passwordsDontMatch,
  notConfirmed,

  /// This device already has a vault, and it can only have one.
  vaultExists,

  /// The app's own folders can't be found or used.
  storageUnavailable,

  /// The secure store failed. Nothing weaker is used instead.
  secureStoreFailed,

  /// A Secret Key is stored, but this device can't read it any more.
  secretKeyUnusable,
  secretKeyMissing,
  syncLoginStoreFailed,

  /// Keys of an earlier install couldn't be deleted.
  leftoverKeysNotCleared,

  /// The vault is still there, locked.
  vaultNotDeleted,

  /// The vault is gone, but something kept for it is still on this device.
  vaultLeftovers,

  invalidDraft,

  clipboardFailed,
  screenProtectionFailed,

  /// The screen is recorded or mirrored, so secrets stay hidden.
  screenCaptured,

  filePickerUnavailable,
  fileFailed,
  fileTooLarge,
  fileEmpty,
  pdfFailed,

  /// The user closed the prompt. Not worth a message.
  biometricCancelled,
  biometricLockout,

  /// Biometric unlock was turned off and has to be set up again.
  biometricChanged,
  biometricUnavailable,
  biometricFailed,

  scanCameraDenied,
  scanUnavailable,
  scanTooLarge,
  scanFailed,

  /// Older versions of macOS can't scan the screen.
  scanScreenUnavailable,

  /// There is no QR code in the picture.
  scanNothingFound,
  scanNotServerCode,
  scanNotTotpCode,

  invalidServerLink,

  /// The server couldn't be reached to delete its copy. Sync is still on.
  syncCopyNotDeleted,

  /// A setup link was opened before there is a vault.
  serverLinkWithoutVault,

  /// Another app sent its passwords, but there is no vault for them.
  transferWithoutVault,

  /// No app on this device can send its passwords.
  transferNoSender,
  transferFailed,
  linkNotOpened,
  systemSettingsUnavailable,

  /// The system didn't take the list of accounts, or didn't empty it.
  suggestionsNotTurnedOn,
  suggestionsNotTurnedOff,
}

final class AppException implements Exception {
  const AppException(this.error);

  final AppError error;

  @override
  String toString() => 'AppException(${error.name})';
}
