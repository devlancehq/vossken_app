import '../../domain/errors.dart';
import '../../l10n/l10n.dart';

/// What to tell the user about [error].
String errorText(AppLocalizations l10n, Exception error) => switch (error) {
  AppException(error: AppError.vaultExists) => l10n.errorVaultExists,
  AppException(error: AppError.storageUnavailable) => l10n.errorStorage,
  AppException(
    error: AppError.secureStoreFailed || AppError.leftoverKeysNotCleared,
  ) =>
    l10n.errorSecureStore,
  AppException(
    error: AppError.secretKeyMissing || AppError.secretKeyUnusable,
  ) =>
    l10n.errorSecretKey,
  AppException(error: AppError.vaultNotDeleted) => l10n.errorVaultNotDeleted,
  AppException(error: AppError.vaultLeftovers) => l10n.errorVaultLeftovers,
  AppException(error: AppError.screenProtectionFailed) =>
    l10n.errorScreenProtection,
  AppException(error: AppError.screenCaptured) => l10n.errorScreenCaptured,
  AppException(error: AppError.biometricLockout) => l10n.errorBiometricLockout,
  AppException(error: AppError.biometricUnavailable) =>
    l10n.errorBiometricUnavailable,
  AppException(error: AppError.biometricChanged) => l10n.errorBiometricChanged,
  AppException(error: AppError.biometricFailed) => l10n.errorBiometricFailed,
  AppException(error: AppError.linkNotOpened) => l10n.errorLink,
  AppException(error: AppError.suggestionsNotTurnedOn) =>
    l10n.errorSuggestionsOn,
  AppException(error: AppError.suggestionsNotTurnedOff) =>
    l10n.errorSuggestionsOff,
  AppException(error: AppError.clipboardFailed) => l10n.errorClipboard,
  AppException(error: AppError.filePickerUnavailable) => l10n.errorFilePicker,
  AppException(error: AppError.fileFailed || AppError.pdfFailed) =>
    l10n.errorFile,
  AppException(error: AppError.fileTooLarge) => l10n.errorFileTooLarge,
  AppException(error: AppError.syncLoginStoreFailed) =>
    l10n.errorSyncLoginStore,
  AppException(error: AppError.syncCopyNotDeleted) =>
    l10n.errorSyncCopyNotDeleted,
  AppException(error: AppError.invalidServerLink) => l10n.errorServerLink,
  AppException(error: AppError.transferWithoutVault) =>
    l10n.errorTransferNoVault,
  AppException(error: AppError.transferNoSender) => l10n.foreignImportNoSender,
  AppException(error: AppError.transferFailed) =>
    l10n.foreignImportNotReceived,
  AppException(error: AppError.serverLinkWithoutVault) =>
    l10n.errorServerLinkNoVault,
  VosskenException(error: VosskenError.network) => l10n.errorSyncNetwork,
  VosskenException(error: VosskenError.serverError) => l10n.errorSyncServer,
  VosskenException(error: VosskenError.serverUnsupported) =>
    l10n.errorSyncUnsupported,
  VosskenException(error: VosskenError.quotaExceeded) => l10n.errorSyncQuota,
  VosskenException(error: VosskenError.tooManyRequests) =>
    l10n.errorSyncTooMany,
  VosskenException(error: VosskenError.loginNeeded) =>
    l10n.syncLoginNeededText,
  VosskenException(error: VosskenError.serverIdentityChanged) =>
    l10n.syncIdentityChanged,
  VosskenException(error: VosskenError.signedOut) => l10n.syncSignedOutText,
  VosskenException(error: VosskenError.locked) => l10n.errorLocked,
  VosskenException(error: VosskenError.conflict) => l10n.errorItemChanged,
  _ => l10n.errorUnknown,
};
