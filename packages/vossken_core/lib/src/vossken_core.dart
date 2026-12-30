import 'dart:typed_data';

import 'errors.dart';

/// An open vault. The number comes from libvossken and holds no key material;
/// a closed handle is never reused.
extension type const VaultHandle(int id) {}

/// A JSON object returned by libvossken. The shape of each one is documented
/// in vossken_core's cmd/libvossken.
typedef Json = Map<String, Object?>;

/// How [VosskenCore.import] combines a backup with the vault.
enum ImportMode {
  merge,
  replace,
}

/// What to do with the records the last same-vault merge deleted.
enum DeletedRecordsAction {
  restore,
  discard,
}

/// The vault API of libvossken, one method per library function.
///
/// **Secret inputs are consumed.** Every [Uint8List] parameter (passwords,
/// Secret Keys, master keys, refresh tokens, invites, item JSON, search
/// queries) is zeroed when the call ends, whether it succeeds or not. Don't
/// use a buffer again after passing it.
///
/// Every method throws a [VosskenException] when the library returns an error.
abstract interface class VosskenCore {
  /// `{abi, format, kdf, aead, sqlite}`.
  Future<Json> version();

  // Vault lifecycle.

  /// Slow. Creates a vault at [path], unlocked. This is the only time the
  /// Secret Key is returned.
  Future<({VaultHandle handle, String secretKey})> create(
    String path,
    Uint8List password,
  );

  /// Opens the vault file at [path], locked.
  Future<VaultHandle> open(String path);

  /// `{locked, vaultId, deviceId, changeMark}`. `changeMark` moves when
  /// another process wrote to the vault file.
  Future<Json> status(VaultHandle vault);

  /// Slow. → `{damaged: [ids]}`.
  Future<Json> unlock(
    VaultHandle vault,
    Uint8List password,
    Uint8List secretKey,
  );

  /// Never waits for a running unlock or password change.
  Future<void> lock(VaultHandle vault);

  /// Locks and closes the vault. The handle is never valid again.
  Future<void> close(VaultHandle vault);

  /// `{damaged: [ids]}`: records that failed to open.
  Future<Json> damaged(VaultHandle vault);

  /// Slow. Throws [VosskenError.wrongPassword] when it doesn't match.
  Future<void> verifyPassword(VaultHandle vault, Uint8List password);

  /// Slow. The library checks the length rules.
  Future<void> changePassword(VaultHandle vault, Uint8List newPassword);

  // Biometric unlock.

  /// Slow. Checks [password] and returns the 32-byte master key for the
  /// hardware-protected copy. The caller owns the bytes and zeroes them once
  /// they are wrapped.
  Future<Uint8List> biometricKey(VaultHandle vault, Uint8List password);

  /// Slow. → `{damaged: [ids]}`. An outdated master key gives
  /// [VosskenError.wrongPassword].
  Future<Json> unlockWithMasterKey(
    VaultHandle vault,
    Uint8List masterKey,
    Uint8List secretKey,
  );

  /// The biometric-unlock rules for the credential provider's own sheets.
  Future<Json> bioRules(Json request);

  // Items.

  /// `{password}`.
  Future<Json> generatePassword(Json options);

  Future<Json> addItem(VaultHandle vault, Uint8List item);

  /// The item with visible values only. Hidden values come from [reveal] and
  /// [copy].
  Future<Json> getItem(VaultHandle vault, String id);

  /// Throws [VosskenError.conflict] if the item is no longer at [rev].
  Future<Json> updateItem(
    VaultHandle vault,
    String id,
    String rev,
    Uint8List item,
  );

  Future<Json> deleteItem(VaultHandle vault, String id, String rev);

  /// `{id, skippedPasskeys, skippedUnknown}`. [name] is the copy's name.
  Future<Json> duplicateItem(VaultHandle vault, String id, String name);

  /// `{conflicts: [{item, copy, kept, other}]}`: the conflict copies whose
  /// item still exists. `kept` and `other` say where and when each version was
  /// written, or are null when that isn't known.
  Future<Json> listConflicts(VaultHandle vault);

  /// `{item, copy, kept, other, nameSame, folderSame, fields}`: both versions
  /// and which fields differ, without hidden values. `fields` pairs positions
  /// in the field lists of `item` and `copy`.
  Future<Json> getConflict(VaultHandle vault, String copyId);

  /// Settles a conflict. [keep] is `current`, `other` or `both`.
  ///
  /// Throws [VosskenError.conflict] if one of the two has changed since.
  Future<Json> resolveConflict(
    VaultHandle vault,
    String copyId,
    String copyRev,
    String itemRev,
    String keep,
  );

  /// `{value}` of one part of a field, to show it.
  Future<Json> reveal(
    VaultHandle vault,
    String itemId,
    String fieldId,
    String part,
  );

  /// `{value}` of one part of a field, to copy it.
  Future<Json> copy(
    VaultHandle vault,
    String itemId,
    String fieldId,
    String part,
  );

  /// `{code, remaining}`, with `remaining` in seconds.
  Future<Json> totpCode(VaultHandle vault, String itemId, String fieldId);

  /// `{code, remaining}` for a setup key or otpauth URI not yet saved.
  Future<Json> totpPreview(Uint8List value);

  // Folders, lists and search.

  Future<Json> listTree(VaultHandle vault);

  /// Items in [folderId], or at the top level when it is null.
  Future<Json> listItems(VaultHandle vault, {String? folderId});

  /// Items as from [listItems], each with the `match` `{label, text, hidden}` of
  /// a field, or null when the name alone matches.
  Future<Json> search(VaultHandle vault, Uint8List query);

  Future<Json> addFolder(VaultHandle vault, String name, {String? parentId});

  Future<Json> renameFolder(
    VaultHandle vault,
    String id,
    String rev,
    String name,
  );

  /// Moves a record into [parentId], or to the top level when it is null.
  Future<Json> move(
    VaultHandle vault,
    String id,
    String rev, {
    String? parentId,
  });

  Future<Json> folderStats(VaultHandle vault, String id);

  Future<Json> deleteFolder(VaultHandle vault, String id);

  // Multi-select. All or nothing.

  /// `{folders, items}`.
  Future<Json> moveRecords(
    VaultHandle vault,
    List<String> ids, {
    String? targetFolderId,
  });

  /// `{folders, folderNames, subfolders, items, itemsInside}`. Writes nothing.
  Future<Json> deletePreview(VaultHandle vault, List<String> ids);

  Future<Json> deleteRecords(VaultHandle vault, List<String> ids);

  // Backups.

  /// Slow. `{records, damaged}`.
  Future<Json> export(VaultHandle vault, String backupPath);

  /// Slow. A new vault at [vaultPath] from a backup, unlocked.
  Future<({VaultHandle handle, Json result})> restore(
    String vaultPath,
    String backupPath,
    Uint8List password,
    Uint8List secretKey,
  );

  /// Slow. [importProgress] reports on it while it runs.
  Future<Json> import(
    VaultHandle vault,
    String backupPath,
    Uint8List password,
    Uint8List secretKey,
    ImportMode mode,
  );

  /// `{exportedAt, sameVault, bytes}`, read without any key. [vault] is null on
  /// a device without a vault.
  Future<Json> backupInfo(VaultHandle? vault, String backupPath);

  /// Slow.
  Future<Json> importRestoreDeleted(
    VaultHandle vault,
    DeletedRecordsAction action,
  );

  /// `{active, phase, done, total}` of the running import.
  Future<Json> importProgress(VaultHandle vault);

  // Import from other password managers.

  /// Slow.
  Future<Json> importForeignPreview(
    VaultHandle vault,
    String source,
    String format,
    Json options,
    Uint8List filePassword,
  );

  /// Slow. [fileSha256] is the hash the preview returned.
  Future<Json> importForeignCommit(
    VaultHandle vault,
    String source,
    String format,
    Json options,
    String fileSha256,
    Uint8List filePassword,
  );

  /// Slow. [data] is what another app sent, in the FIDO Credential Exchange
  /// Format.
  Future<Json> importReceivedPreview(
    VaultHandle vault,
    Uint8List data,
    Json options,
  );

  /// Slow. [dataSha256] is the hash the preview returned.
  Future<Json> importReceivedCommit(
    VaultHandle vault,
    Uint8List data,
    Json options,
    String dataSha256,
  );

  // Autofill and passkeys.

  Future<Json> credCandidates(VaultHandle vault, Json request);

  /// The names of all logins and passkeys, for the system's own list of
  /// accounts. Without hidden values.
  Future<Json> credIdentities(VaultHandle vault);

  Future<Json> credFill(VaultHandle vault, Json request);

  Future<Json> passkeyCreate(VaultHandle vault, Json request);

  Future<Json> passkeyList(VaultHandle vault, Json request);

  Future<Json> passkeyGet(VaultHandle vault, Json request);

  /// Slow, uses the network. `{verified}`.
  Future<Json> assetLinksCheck(Json request);

  // Sync. Refresh tokens go in consumed and come back as `refreshToken`
  // whenever they may have changed.

  /// Slow. `{origin, pin, api}`. Sends nothing about any vault.
  Future<Json> syncCheckServer(String url, String pin);

  /// Slow. `{refreshToken}`. [invite] may be empty when the server already
  /// has the vault.
  Future<Json> syncEnable(
    VaultHandle vault,
    String url,
    String pin,
    Uint8List invite,
  );

  /// Slow. A new vault file at [path] from the server, unlocked.
  Future<({VaultHandle handle, String refreshToken})> syncJoin(
    String path,
    String url,
    String pin,
    String vaultId,
    Uint8List password,
    Uint8List secretKey,
  );

  /// Slow. Result counts and `refreshToken`. `withheld` or `rolledBack` above
  /// 0 means the server hid changes or sent older versions: warn the user.
  Future<Json> syncNow(VaultHandle vault, Uint8List refreshToken);

  /// `{on, origin, pin, lastSeq, pending, quarantined, loginNeeded,
  /// signedOut, newDevices}`. No network.
  Future<Json> syncStatus(VaultHandle vault);

  /// Slow. Deleting from the server needs the vault unlocked and the server
  /// reachable.
  Future<void> syncDisable(
    VaultHandle vault, {
    required bool deleteFromServer,
  });

  /// Slow. Saved only if the server presents [pin].
  Future<void> syncSetPin(VaultHandle vault, String pin);

  /// Slow. `{refreshToken, damaged}`. [secretKey] may be empty while the vault
  /// is unlocked.
  Future<Json> syncRelogin(
    VaultHandle vault,
    Uint8List password,
    Uint8List secretKey,
  );

  /// Slow. `{devices, refreshToken}`, this device first.
  Future<Json> syncDevices(VaultHandle vault, Uint8List refreshToken);

  /// Slow. `{refreshToken}`.
  Future<Json> syncRevokeDevice(
    VaultHandle vault,
    String deviceId,
    Uint8List refreshToken,
  );

  /// Sets this device's name (`""` = none). The next sync uploads it.
  Future<void> syncRenameDevice(
    VaultHandle vault,
    String name,
    String platform,
  );

  /// Takes a signed-out device off the list. The next sync tells the others.
  /// [platform] is this device's own.
  Future<void> syncRemoveDevice(
    VaultHandle vault,
    String deviceId,
    String platform,
  );

  /// Slow. Signs this device itself out, before its vault is deleted.
  Future<void> syncSignOut(VaultHandle vault);

  /// Marks every device seen so far as known. No network.
  Future<void> syncAckDevices(VaultHandle vault);

  /// Slow. "Join again" after this device was signed out.
  Future<void> syncRejoin(VaultHandle vault, Uint8List password);
}
