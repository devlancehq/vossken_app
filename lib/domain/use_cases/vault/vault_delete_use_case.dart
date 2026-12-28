import 'dart:typed_data';

import '../../../data/repositories/biometric/biometric_repository.dart';
import '../../../data/repositories/clipboard/clipboard_repository.dart';
import '../../../data/repositories/credentials/credentials_repository.dart';
import '../../../data/repositories/secret_key/secret_key_repository.dart';
import '../../../data/repositories/session/session_repository.dart';
import '../../../data/repositories/settings/settings_repository.dart';
import '../../../data/repositories/sync/sync_repository.dart';
import '../../../utils/bytes.dart';
import '../../../utils/result.dart';
import '../../errors.dart';
import '../../models/vault/vault_state.dart';
import '../app/settings_apply_use_case.dart';

/// Deletes the vault and everything kept for it on this device. Backups and a
/// copy on a server stay.
class VaultDeleteUseCase {
  const VaultDeleteUseCase({
    required this._sessionRepository,
    required this._secretKeyRepository,
    required this._biometricRepository,
    required this._syncRepository,
    required this._credentialsRepository,
    required this._settingsRepository,
    required this._clipboardRepository,
    required this._settingsApplyUseCase,
  });

  final SessionRepository _sessionRepository;
  final SecretKeyRepository _secretKeyRepository;
  final BiometricRepository _biometricRepository;
  final SyncRepository _syncRepository;
  final CredentialsRepository _credentialsRepository;
  final SettingsRepository _settingsRepository;
  final ClipboardRepository _clipboardRepository;
  final SettingsApplyUseCase _settingsApplyUseCase;

  /// Slow. [password] is zeroed. [isConfirmed] is the user's explicit yes.
  /// Nothing is deleted without it and the right password.
  ///
  /// The error is [AppError.vaultLeftovers] if the vault itself is gone, but
  /// something else is left on this device.
  Future<Result<void>> delete(
    Uint8List password, {
    required bool isConfirmed,
  }) async {
    if (!isConfirmed) {
      wipe(password);
      return const Result.error(AppException(AppError.notConfirmed));
    }
    final deleted = await _sessionRepository.deleteVault(
      password,
      onVerified: _signOut,
    );
    if (deleted
        case Error(
          :final error,
        )
        when _sessionRepository.state != VaultState.none) {
      return switch (error) {
        AppException(error: AppError.fileFailed) => const Result.error(
          AppException(AppError.vaultNotDeleted),
        ),
        _ => deleted,
      };
    }
    final results = [
      deleted,
      await _secretKeyRepository.delete(),
      await _biometricRepository.disable(),
      await _syncRepository.forget(),
      await _credentialsRepository.forget(),
      await _settingsRepository.reset(),
      await _clipboardRepository.clear(),
      await _settingsApplyUseCase.apply(),
    ];
    return results.any((result) => result is Error<void>)
        ? const Result.error(AppException(AppError.vaultLeftovers))
        : const Result.ok(null);
  }

  /// Otherwise the other devices would list this one as if it still synced.
  /// Without the server the vault is deleted all the same.
  Future<void> _signOut() async {
    final sync = _syncRepository.status;
    if (sync.on && !sync.signedOut) await _syncRepository.signOutThisDevice();
  }
}
