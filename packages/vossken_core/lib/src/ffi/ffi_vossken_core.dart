import 'dart:convert';
import 'dart:ffi';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import '../errors.dart';
import '../vossken_core.dart';
import 'libvossken.g.dart';
import 'native.dart';

/// The libvossken ABI these bindings are written for.
const libvosskenAbi = 1;

/// [VosskenCore] over libvossken, bundled into the app by this package's build
/// hook.
///
/// - Every result is decoded straight from native memory and freed with
///   vossken_free_string, which zeroes it first.
/// - Secret inputs are copied into native memory and the caller's buffer is
///   zeroed at once. The copy is zeroed and freed when the call ends.
/// - Slow calls (Argon2id, file and network work) run in [Isolate.run]. A
///   worker gets a secret only as the address and length of its native copy,
///   so the secret is never copied into the worker's heap. Closures sent to a
///   worker must capture only ints, strings and [Buf]s.
/// - Nothing here logs arguments or results.
final class FfiVosskenCore implements VosskenCore {
  FfiVosskenCore._();

  /// Checks that libvossken is bundled and has ABI [libvosskenAbi]. Throws
  /// [LibvosskenUnavailable] otherwise, so the app never runs against a
  /// library it wasn't built for.
  static Future<FfiVosskenCore> load() async {
    final core = FfiVosskenCore._();
    final Json v;
    try {
      v = await core.version();
    } on ArgumentError {
      // No library for this platform in the build.
      throw const LibvosskenUnavailable();
    } on VosskenException {
      throw const LibvosskenUnavailable();
    }
    if (v['abi'] != libvosskenAbi) throw const LibvosskenUnavailable();
    return core;
  }

  /// Runs [call] in a worker isolate.
  static Future<Json> _slow(Pointer<Char> Function(Arena a) call) =>
      Isolate.run(() => run(call));

  static Future<Json> _fast(Pointer<Char> Function(Arena a) call) async =>
      run(call);

  static Future<void> _done(Future<Json> call) async {
    await call;
  }

  static String _ids(List<String> ids) => jsonEncode(ids);

  @override
  Future<Json> version() => _fast((a) => vossken_version());

  // Vault lifecycle.

  @override
  Future<({VaultHandle handle, String secretKey})> create(
    String path,
    Uint8List password,
  ) async {
    final data = await withSecrets(
      [password],
      (b) => _slow(
        (a) => vossken_create(str(a, path), b[0].ptr, b[0].length),
      ),
    );
    if (data case {'handle': final int h, 'secretKey': final String sk}) {
      return (handle: VaultHandle(h), secretKey: sk);
    }
    throw const VosskenException(VosskenError.internal, 'Bad result');
  }

  @override
  Future<VaultHandle> open(String path) async {
    final data = await _fast((a) => vossken_open(str(a, path)));
    return _handle(data);
  }

  static VaultHandle _handle(Json data) {
    if (data case {'handle': final int h}) return VaultHandle(h);
    throw const VosskenException(VosskenError.internal, 'Bad result');
  }

  @override
  Future<Json> status(VaultHandle vault) =>
      _fast((a) => vossken_status(vault.id));

  @override
  Future<Json> unlock(
    VaultHandle vault,
    Uint8List password,
    Uint8List secretKey,
  ) => withSecrets(
    [password, secretKey],
    (b) => _slow(
      (a) => vossken_unlock(
        vault.id,
        b[0].ptr,
        b[0].length,
        b[1].ptr,
        b[1].length,
      ),
    ),
  );

  @override
  Future<void> lock(VaultHandle vault) =>
      _done(_fast((a) => vossken_lock(vault.id)));

  @override
  Future<void> close(VaultHandle vault) =>
      _done(_fast((a) => vossken_close(vault.id)));

  @override
  Future<Json> damaged(VaultHandle vault) =>
      _fast((a) => vossken_damaged(vault.id));

  @override
  Future<void> verifyPassword(VaultHandle vault, Uint8List password) => _done(
    withSecrets(
      [password],
      (b) => _slow(
        (a) => vossken_verify_password(vault.id, b[0].ptr, b[0].length),
      ),
    ),
  );

  @override
  Future<void> changePassword(VaultHandle vault, Uint8List newPassword) =>
      _done(
        withSecrets(
          [newPassword],
          (b) => _slow(
            (a) => vossken_change_password(vault.id, b[0].ptr, b[0].length),
          ),
        ),
      );

  // Biometric unlock.

  static const _masterKeySize = 32;

  @override
  Future<Uint8List> biometricKey(VaultHandle vault, Uint8List password) =>
      withSecrets([password, Uint8List(_masterKeySize)], (b) async {
        // b[1] is the zeroed output buffer; withSecrets zeroes and frees it.
        await _slow(
          (a) => vossken_biometric_key(
            vault.id,
            b[0].ptr,
            b[0].length,
            b[1].ptr,
            b[1].length,
          ),
        );
        return Uint8List.fromList(b[1].ptr.asTypedList(_masterKeySize));
      });

  @override
  Future<Json> unlockWithMasterKey(
    VaultHandle vault,
    Uint8List masterKey,
    Uint8List secretKey,
  ) => withSecrets(
    [masterKey, secretKey],
    (b) => _slow(
      (a) => vossken_unlock_with_master_key(
        vault.id,
        b[0].ptr,
        b[0].length,
        b[1].ptr,
        b[1].length,
      ),
    ),
  );

  @override
  Future<Json> bioRules(Json request) => withSecrets(
    [jsonBytes(request)],
    (b) => _fast((a) => vossken_bio_rules(b[0].ptr, b[0].length)),
  );

  // Items.

  @override
  Future<Json> generatePassword(Json options) => withSecrets(
    [jsonBytes(options)],
    (b) => _fast((a) => vossken_generate_password(b[0].ptr, b[0].length)),
  );

  @override
  Future<Json> addItem(VaultHandle vault, Uint8List item) => withSecrets(
    [item],
    (b) => _fast((a) => vossken_add_item(vault.id, b[0].ptr, b[0].length)),
  );

  @override
  Future<Json> getItem(VaultHandle vault, String id) =>
      _fast((a) => vossken_get_item(vault.id, str(a, id)));

  @override
  Future<Json> updateItem(
    VaultHandle vault,
    String id,
    String rev,
    Uint8List item,
  ) => withSecrets(
    [item],
    (b) => _fast(
      (a) => vossken_update_item(
        vault.id,
        str(a, id),
        str(a, rev),
        b[0].ptr,
        b[0].length,
      ),
    ),
  );

  @override
  Future<Json> deleteItem(VaultHandle vault, String id, String rev) =>
      _fast((a) => vossken_delete_item(vault.id, str(a, id), str(a, rev)));

  @override
  Future<Json> duplicateItem(VaultHandle vault, String id, String name) =>
      _fast(
        (a) => vossken_duplicate_item(vault.id, str(a, id), str(a, name)),
      );

  @override
  Future<Json> listConflicts(VaultHandle vault) =>
      _fast((_) => vossken_list_conflicts(vault.id));

  @override
  Future<Json> getConflict(VaultHandle vault, String copyId) =>
      _fast((a) => vossken_get_conflict(vault.id, str(a, copyId)));

  @override
  Future<Json> resolveConflict(
    VaultHandle vault,
    String copyId,
    String copyRev,
    String itemRev,
    String keep,
  ) => _fast(
    (a) => vossken_resolve_conflict(
      vault.id,
      str(a, copyId),
      str(a, copyRev),
      str(a, itemRev),
      str(a, keep),
    ),
  );

  @override
  Future<Json> reveal(
    VaultHandle vault,
    String itemId,
    String fieldId,
    String part,
  ) => _fast(
    (a) => vossken_reveal(
      vault.id,
      str(a, itemId),
      str(a, fieldId),
      str(a, part),
    ),
  );

  @override
  Future<Json> copy(
    VaultHandle vault,
    String itemId,
    String fieldId,
    String part,
  ) => _fast(
    (a) => vossken_copy(
      vault.id,
      str(a, itemId),
      str(a, fieldId),
      str(a, part),
    ),
  );

  @override
  Future<Json> totpCode(VaultHandle vault, String itemId, String fieldId) =>
      _fast(
        (a) => vossken_totp_code(vault.id, str(a, itemId), str(a, fieldId)),
      );

  @override
  Future<Json> totpPreview(Uint8List value) => withSecrets(
    [value],
    (b) => _fast((a) => vossken_totp_preview(b[0].ptr, b[0].length)),
  );

  // Folders, lists and search.

  @override
  Future<Json> listTree(VaultHandle vault) =>
      _fast((a) => vossken_list_tree(vault.id));

  @override
  Future<Json> listItems(VaultHandle vault, {String? folderId}) =>
      _fast((a) => vossken_list_items(vault.id, optStr(a, folderId)));

  @override
  Future<Json> search(VaultHandle vault, Uint8List query) => withSecrets(
    [query],
    (b) => _fast((a) => vossken_search(vault.id, b[0].ptr, b[0].length)),
  );

  @override
  Future<Json> addFolder(VaultHandle vault, String name, {String? parentId}) =>
      _fast(
        (a) => vossken_add_folder(vault.id, str(a, name), optStr(a, parentId)),
      );

  @override
  Future<Json> renameFolder(
    VaultHandle vault,
    String id,
    String rev,
    String name,
  ) => _fast(
    (a) => vossken_rename_folder(
      vault.id,
      str(a, id),
      str(a, rev),
      str(a, name),
    ),
  );

  @override
  Future<Json> move(
    VaultHandle vault,
    String id,
    String rev, {
    String? parentId,
  }) => _fast(
    (a) => vossken_move(
      vault.id,
      str(a, id),
      str(a, rev),
      optStr(a, parentId),
    ),
  );

  @override
  Future<Json> folderStats(VaultHandle vault, String id) =>
      _fast((a) => vossken_folder_stats(vault.id, str(a, id)));

  @override
  Future<Json> deleteFolder(VaultHandle vault, String id) =>
      _fast((a) => vossken_delete_folder(vault.id, str(a, id)));

  // Multi-select.

  @override
  Future<Json> moveRecords(
    VaultHandle vault,
    List<String> ids, {
    String? targetFolderId,
  }) {
    final list = _ids(ids);
    return _fast(
      (a) => vossken_move_records(
        vault.id,
        str(a, list),
        optStr(a, targetFolderId),
      ),
    );
  }

  @override
  Future<Json> deletePreview(VaultHandle vault, List<String> ids) {
    final list = _ids(ids);
    return _fast((a) => vossken_delete_preview(vault.id, str(a, list)));
  }

  @override
  Future<Json> deleteRecords(VaultHandle vault, List<String> ids) {
    final list = _ids(ids);
    return _fast((a) => vossken_delete_records(vault.id, str(a, list)));
  }

  // Backups.

  @override
  Future<Json> export(VaultHandle vault, String backupPath) =>
      _slow((a) => vossken_export(vault.id, str(a, backupPath)));

  @override
  Future<({VaultHandle handle, Json result})> restore(
    String vaultPath,
    String backupPath,
    Uint8List password,
    Uint8List secretKey,
  ) async {
    final data = await withSecrets(
      [password, secretKey],
      (b) => _slow(
        (a) => vossken_restore(
          str(a, vaultPath),
          str(a, backupPath),
          b[0].ptr,
          b[0].length,
          b[1].ptr,
          b[1].length,
        ),
      ),
    );
    if (data case {'handle': final int h, 'result': final Json result}) {
      return (handle: VaultHandle(h), result: result);
    }
    throw const VosskenException(VosskenError.internal, 'Bad result');
  }

  @override
  Future<Json> import(
    VaultHandle vault,
    String backupPath,
    Uint8List password,
    Uint8List secretKey,
    ImportMode mode,
  ) {
    final m = mode.name;
    return withSecrets(
      [password, secretKey],
      (b) => _slow(
        (a) => vossken_import(
          vault.id,
          str(a, backupPath),
          b[0].ptr,
          b[0].length,
          b[1].ptr,
          b[1].length,
          str(a, m),
        ),
      ),
    );
  }

  @override
  Future<Json> backupInfo(VaultHandle? vault, String backupPath) =>
      _fast((a) => vossken_backup_info(vault?.id ?? 0, str(a, backupPath)));

  @override
  Future<Json> importRestoreDeleted(
    VaultHandle vault,
    DeletedRecordsAction action,
  ) {
    final name = action.name;
    return _slow(
      (a) => vossken_import_restore_deleted(vault.id, str(a, name)),
    );
  }

  @override
  Future<Json> importProgress(VaultHandle vault) =>
      _fast((a) => vossken_import_progress(vault.id));

  // Import from other password managers.

  @override
  Future<Json> importForeignPreview(
    VaultHandle vault,
    String source,
    String format,
    Json options,
    Uint8List filePassword,
  ) => withSecrets(
    [jsonBytes(options), filePassword],
    (b) => _slow(
      (a) => vossken_import_foreign_preview(
        vault.id,
        str(a, source),
        str(a, format),
        b[0].ptr,
        b[0].length,
        b[1].ptr,
        b[1].length,
      ),
    ),
  );

  @override
  Future<Json> importForeignCommit(
    VaultHandle vault,
    String source,
    String format,
    Json options,
    String fileSha256,
    Uint8List filePassword,
  ) => withSecrets(
    [jsonBytes(options), filePassword],
    (b) => _slow(
      (a) => vossken_import_foreign_commit(
        vault.id,
        str(a, source),
        str(a, format),
        b[0].ptr,
        b[0].length,
        str(a, fileSha256),
        b[1].ptr,
        b[1].length,
      ),
    ),
  );

  @override
  Future<Json> importReceivedPreview(
    VaultHandle vault,
    Uint8List data,
    Json options,
  ) => withSecrets(
    [data, jsonBytes(options)],
    (b) => _slow(
      (a) => vossken_import_received_preview(
        vault.id,
        b[0].ptr,
        b[0].length,
        b[1].ptr,
        b[1].length,
      ),
    ),
  );

  @override
  Future<Json> importReceivedCommit(
    VaultHandle vault,
    Uint8List data,
    Json options,
    String dataSha256,
  ) => withSecrets(
    [data, jsonBytes(options)],
    (b) => _slow(
      (a) => vossken_import_received_commit(
        vault.id,
        b[0].ptr,
        b[0].length,
        b[1].ptr,
        b[1].length,
        str(a, dataSha256),
      ),
    ),
  );

  // Autofill and passkeys.

  @override
  Future<Json> credCandidates(VaultHandle vault, Json request) => withSecrets(
    [jsonBytes(request)],
    (b) => _fast(
      (a) => vossken_cred_candidates(vault.id, b[0].ptr, b[0].length),
    ),
  );

  @override
  Future<Json> credIdentities(VaultHandle vault) =>
      _fast((a) => vossken_cred_identities(vault.id));

  @override
  Future<Json> credFill(VaultHandle vault, Json request) => withSecrets(
    [jsonBytes(request)],
    (b) => _fast((a) => vossken_cred_fill(vault.id, b[0].ptr, b[0].length)),
  );

  @override
  Future<Json> passkeyCreate(VaultHandle vault, Json request) => withSecrets(
    [jsonBytes(request)],
    (b) => _fast(
      (a) => vossken_passkey_create(vault.id, b[0].ptr, b[0].length),
    ),
  );

  @override
  Future<Json> passkeyList(VaultHandle vault, Json request) => withSecrets(
    [jsonBytes(request)],
    (b) => _fast(
      (a) => vossken_passkey_list(vault.id, b[0].ptr, b[0].length),
    ),
  );

  @override
  Future<Json> passkeyGet(VaultHandle vault, Json request) => withSecrets(
    [jsonBytes(request)],
    (b) => _fast(
      (a) => vossken_passkey_get(vault.id, b[0].ptr, b[0].length),
    ),
  );

  @override
  Future<Json> assetLinksCheck(Json request) => withSecrets(
    [jsonBytes(request)],
    (b) => _slow((a) => vossken_assetlinks_check(b[0].ptr, b[0].length)),
  );

  // Sync.

  @override
  Future<Json> syncCheckServer(String url, String pin) =>
      _slow((a) => vossken_sync_check_server(str(a, url), str(a, pin)));

  @override
  Future<Json> syncEnable(
    VaultHandle vault,
    String url,
    String pin,
    Uint8List invite,
  ) => withSecrets(
    [invite],
    (b) => _slow(
      (a) => vossken_sync_enable(
        vault.id,
        str(a, url),
        str(a, pin),
        b[0].ptr,
        b[0].length,
      ),
    ),
  );

  @override
  Future<({VaultHandle handle, String refreshToken})> syncJoin(
    String path,
    String url,
    String pin,
    String vaultId,
    Uint8List password,
    Uint8List secretKey,
  ) async {
    final data = await withSecrets(
      [password, secretKey],
      (b) => _slow(
        (a) => vossken_sync_join(
          str(a, path),
          str(a, url),
          str(a, pin),
          str(a, vaultId),
          b[0].ptr,
          b[0].length,
          b[1].ptr,
          b[1].length,
        ),
      ),
    );
    if (data case {'handle': final int h, 'refreshToken': final String t}) {
      return (handle: VaultHandle(h), refreshToken: t);
    }
    throw const VosskenException(VosskenError.internal, 'Bad result');
  }

  @override
  Future<Json> syncNow(VaultHandle vault, Uint8List refreshToken) =>
      withSecrets(
        [refreshToken],
        (b) => _slow((a) => vossken_sync_now(vault.id, b[0].ptr, b[0].length)),
      );

  @override
  Future<Json> syncStatus(VaultHandle vault) =>
      _fast((a) => vossken_sync_status(vault.id));

  @override
  Future<void> syncDisable(
    VaultHandle vault, {
    required bool deleteFromServer,
  }) {
    final delete = deleteFromServer ? 1 : 0;
    return _done(_slow((a) => vossken_sync_disable(vault.id, delete)));
  }

  @override
  Future<void> syncSetPin(VaultHandle vault, String pin) =>
      _done(_slow((a) => vossken_sync_set_pin(vault.id, str(a, pin))));

  @override
  Future<Json> syncRelogin(
    VaultHandle vault,
    Uint8List password,
    Uint8List secretKey,
  ) => withSecrets(
    [password, secretKey],
    (b) => _slow(
      (a) => vossken_sync_relogin(
        vault.id,
        b[0].ptr,
        b[0].length,
        b[1].ptr,
        b[1].length,
      ),
    ),
  );

  @override
  Future<Json> syncDevices(VaultHandle vault, Uint8List refreshToken) =>
      withSecrets(
        [refreshToken],
        (b) => _slow(
          (a) => vossken_sync_devices(vault.id, b[0].ptr, b[0].length),
        ),
      );

  @override
  Future<Json> syncRevokeDevice(
    VaultHandle vault,
    String deviceId,
    Uint8List refreshToken,
  ) => withSecrets(
    [refreshToken],
    (b) => _slow(
      (a) => vossken_sync_revoke_device(
        vault.id,
        str(a, deviceId),
        b[0].ptr,
        b[0].length,
      ),
    ),
  );

  @override
  Future<void> syncRenameDevice(
    VaultHandle vault,
    String name,
    String platform,
  ) => _done(
    _fast(
      (a) => vossken_sync_rename_device(
        vault.id,
        str(a, name),
        str(a, platform),
      ),
    ),
  );

  @override
  Future<void> syncRemoveDevice(
    VaultHandle vault,
    String deviceId,
    String platform,
  ) => _done(
    _fast(
      (a) => vossken_sync_remove_device(
        vault.id,
        str(a, deviceId),
        str(a, platform),
      ),
    ),
  );

  @override
  Future<void> syncSignOut(VaultHandle vault) =>
      _done(_slow((a) => vossken_sync_sign_out(vault.id)));

  @override
  Future<void> syncAckDevices(VaultHandle vault) =>
      _done(_fast((a) => vossken_sync_ack_devices(vault.id)));

  @override
  Future<void> syncRejoin(VaultHandle vault, Uint8List password) => _done(
    withSecrets(
      [password],
      (b) => _slow(
        (a) => vossken_sync_rejoin(vault.id, b[0].ptr, b[0].length),
      ),
    ),
  );
}
