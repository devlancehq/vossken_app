import 'package:flutter/foundation.dart';

import '../../../domain/models/vault/unlock_result.dart';
import '../../../domain/models/vault/vault_state.dart';
import '../../../utils/result.dart';

/// Finds, creates, unlocks, locks and deletes the vault.
///
/// Listeners are told when [state] changes. When it leaves
/// [VaultState.unlocked], anything shown from the vault must be cleared.
/// Every [Uint8List] passed in is zeroed when the call ends, whether it
/// succeeds or not.
abstract class SessionRepository extends ChangeNotifier {
  VaultState get state;

  bool get isUnlocked => state == VaultState.unlocked;

  /// Looks for a vault on this device and opens it, locked. If the file can't
  /// be opened, the state is still locked, so that unlocking tries again.
  Future<Result<VaultState>> load();

  /// Whether there is a vault file. Leaves [state] as it is.
  Future<Result<bool>> vaultExists();

  /// Slow. Creates a vault, unlocked, and returns its Secret Key. This is the
  /// only time the core gives it out.
  Future<Result<String>> create(Uint8List password);

  /// Slow. A wrong password and a wrong Secret Key give the same error.
  Future<Result<UnlockResult>> unlock(Uint8List password, Uint8List secretKey);

  /// Unlocks with a key from [biometricKey]. If the key is outdated, the
  /// error is the one for a wrong password.
  Future<Result<UnlockResult>> unlockWithMasterKey(
    Uint8List masterKey,
    Uint8List secretKey,
  );

  /// The state is locked at once, even if the result is an error. After an
  /// error, call it again.
  Future<Result<void>> lock();

  /// Slow.
  Future<Result<void>> verifyPassword(Uint8List password);

  /// Slow. Changes nothing unless [current] is right.
  Future<Result<void>> changePassword(Uint8List current, Uint8List next);

  /// Slow. The master key to keep behind biometrics. The caller zeroes it.
  Future<Result<Uint8List>> biometricKey(Uint8List password);

  /// What a biometric key is bound to. Not a secret. Works on a locked vault.
  Future<Result<String>> biometricBinding();

  /// Not a secret. Works on a locked vault.
  Future<Result<String>> vaultId();

  /// Ids of the records that can't be opened.
  Future<Result<List<String>>> damagedIds();

  /// Whether another process wrote to the vault since the last look. If so,
  /// open lists are told to reload. False while the vault is locked.
  Future<Result<bool>> checkOutsideChanges();

  /// Slow. Deletes the vault file for good. Deletes nothing unless [password]
  /// is right and the vault could be locked. [onVerified] runs before that,
  /// once the password is known to be right.
  Future<Result<void>> deleteVault(
    Uint8List password, {
    Future<void> Function()? onVerified,
  });
}
