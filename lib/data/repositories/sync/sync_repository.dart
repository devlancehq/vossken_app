import 'package:flutter/foundation.dart';

import '../../../domain/models/sync/sync_device.dart';
import '../../../domain/models/sync/sync_phase.dart';
import '../../../domain/models/sync/sync_result.dart';
import '../../../domain/models/sync/sync_server.dart';
import '../../../domain/models/sync/sync_status.dart';
import '../../../utils/result.dart';

/// Sync of the open vault with the user's server.
///
/// Runs start after unlock, shortly after a local change, at a fixed interval
/// while the vault is unlocked and the app is in the foreground, and on
/// [syncNow]. There is no sync in the background. Calls that need the server
/// login take turns, so two never run at once.
///
/// The login's refresh token stays in the system's secure store. It never
/// leaves this repository. If the store fails, the call fails with
/// `AppError.syncLoginStoreFailed` and nothing weaker is used. Without a
/// stored token the unlocked vault logs in again with its own key.
///
/// Every [Uint8List] is a secret and zeroed when the call ends.
abstract class SyncRepository extends ChangeNotifier {
  SyncPhase get phase;

  /// The last status read from the vault file.
  SyncStatus get status;

  /// When a run last succeeded since the app started.
  DateTime? get lastSyncedAt;

  /// Why the last run failed, if [phase] doesn't say it.
  Exception? get problem;

  /// What the last successful run did.
  SyncResult? get lastResult;

  /// Tells whether the app is in the foreground.
  void setForeground(bool foreground);

  /// Reads the status from the vault file. Also works while the vault is
  /// locked.
  Future<Result<SyncStatus>> refreshStatus();

  /// Syncs once, after any call that is still running.
  Future<Result<SyncResult>> syncNow();

  /// Checks the address, the key and the version of a server. Sends nothing
  /// about the vault.
  Future<Result<SyncServer>> checkServer(String url, String pin);

  /// Turns sync on for the unlocked vault and starts the first run. [invite]
  /// is empty if the server already has the vault.
  ///
  /// Sync is on even if this fails with `AppError.syncLoginStoreFailed`.
  Future<Result<void>> enable(
    SyncServer server,
    Uint8List invite, {
    String deviceName = '',
  });

  /// Creates this device's vault from the server and leaves it unlocked.
  ///
  /// The vault is there and unlocked even if this fails with
  /// `AppError.syncLoginStoreFailed`. The caller decides whether to keep it.
  Future<Result<void>> join(
    SyncServer server,
    String vaultId,
    Uint8List password,
    Uint8List secretKey, {
    String deviceName = '',
  });

  /// Turns sync off. The vault stays on this device. [deleteFromServer] needs
  /// the vault unlocked and the server reachable.
  Future<Result<void>> disable({required bool deleteFromServer});

  /// Trusts the server's new key, if the server really presents it.
  Future<Result<void>> setPin(String pin);

  /// Logs in after the master password was changed on another device and
  /// returns the IDs of damaged records.
  ///
  /// A locked vault also needs its [secretKey] and is unlocked by this.
  Future<Result<List<String>>> relogin(
    Uint8List password, {
    Uint8List? secretKey,
  });

  /// Joins again after another device signed this one out.
  Future<Result<void>> rejoin(Uint8List password);

  /// Deletes the stored login, for when the vault was deleted.
  Future<Result<void>> forget();

  /// The devices that sync this vault, this one first. Syncs before it looks.
  Future<Result<List<SyncDevice>>> devices();

  /// Signs another device out of sync.
  Future<Result<void>> revokeDevice(String deviceId);

  /// Takes a signed-out device off the list, here and on the other devices.
  Future<Result<void>> removeDevice(String deviceId);

  /// Signs this device itself out, before its vault is deleted.
  Future<Result<void>> signOutThisDevice();

  /// The name to suggest for this device: its model, never a name the user
  /// gave it.
  Future<Result<String>> defaultDeviceName();

  /// Names this device. Empty removes the name. The next run uploads it.
  Future<Result<void>> renameDevice(String name);

  /// Marks every device seen so far as known.
  Future<Result<void>> acknowledgeDevices();
}
