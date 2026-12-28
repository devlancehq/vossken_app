abstract final class Routes {
  static const start = '/';
  static const welcome = '/welcome';
  static const createVault = '$welcome/$createVaultRelative';
  static const createVaultRelative = 'create-vault';

  /// Makes a backup the vault of a device without one.
  static const restoreVault = '$welcome/$restoreVaultRelative';
  static const restoreVaultRelative = 'restore-vault';

  /// Makes a vault from a server the vault of a device without one.
  static const joinVault = '$welcome/$joinVaultRelative';
  static const joinVaultRelative = 'join-vault';

  /// Takes this device's name in `extra`.
  static const vaultJoined = '/vault-joined';

  /// Needs the `ImportResult` in `extra`.
  static const vaultRestored = '/vault-restored';
  static const emergencyKit = '/emergency-kit';
  static const unlock = '/unlock';
  static const vault = '/vault';
  static const newItem = '/new-item';

  /// A new item that is saved in a folder, or at the top level for null.
  static String newItemIn(String? folderId) => folderId == null
      ? newItem
      : '$newItem?$folderParameter=${Uri.encodeQueryComponent(folderId)}';

  /// On desktop the vault shows them instead.
  static const allItemsRelative = 'all-items';
  static const allItems = '$vault/$allItemsRelative';

  /// On desktop the search is a dialog instead.
  static const searchRelative = 'search';

  /// Can be limited to a folder, unless [folderId] is null.
  static String search([String? folderId]) => folderId == null
      ? '$vault/$searchRelative'
      : '$vault/$searchRelative'
            '?$folderParameter=${Uri.encodeQueryComponent(folderId)}';

  /// One folder, by its id. On desktop the vault shows it instead.
  static const folderRelative = 'folder/:$folderParameter';
  static const folderParameter = 'folder';
  static String folder(String id) =>
      '$vault/folder/${Uri.encodeComponent(id)}';

  /// The details of one item, by its id.
  static const itemPattern = '/item/:$itemId';
  static const itemId = 'id';
  static String item(String id) => '/item/${Uri.encodeComponent(id)}';

  static const editItemPattern = '$itemPattern/edit';
  static String editItem(String id) => '${item(id)}/edit';

  /// Lets the user pick a folder for the ids in `extra`. Returns what was
  /// moved. On desktop it is a dialog instead.
  static const move = '/move';

  static const generator = '/generator';
  static const settings = '/settings';

  /// A page over the tabs. Returns true once it is changed. On desktop it is a
  /// dialog instead.
  static const changePassword = '$settings/change-password';

  /// A page over the tabs. Returns the result once a backup is saved. On
  /// desktop it is a dialog instead.
  static const exportBackup = '$settings/export-backup';

  /// Imports a backup into the open vault. A page over the tabs on phones.
  static const importBackup = '$settings/$importBackupRelative';
  static const importBackupRelative = 'import-backup';

  /// Imports another app's export. A page over the tabs on phones.
  static const importForeign = '$settings/$importForeignRelative';
  static const importForeignRelative = 'import-from-app';

  /// How sync is doing. A page over the tabs on phones.
  static const sync = '$settings/$syncRelative';
  static const syncRelative = 'sync';

  /// Turns sync on. A page over the tabs on phones, which returns true once
  /// it is on.
  static const setUpSync = '$sync/$setUpSyncRelative';
  static const setUpSyncRelative = 'set-up';

  /// The devices that sync the vault. A page over the tabs on phones.
  static const syncDevices = '$sync/$syncDevicesRelative';
  static const syncDevicesRelative = 'devices';

  /// The conflict copies to check. A page over the tabs. On desktop it is a
  /// dialog instead.
  static const conflicts = '$sync/conflicts';

  /// Asks which version of an item to keep. A page over the tabs, which
  /// returns the choice once it is carried out.
  static const conflictPattern = '$conflicts/:$conflictParameter';
  static const conflictParameter = 'copyId';
  static String conflict(String copyId) =>
      '$conflicts/${Uri.encodeComponent(copyId)}';

  /// Takes the pin of a server that got a new key. A page over the tabs on
  /// phones, which returns true once the pin is saved.
  static const serverPin = '$sync/$serverPinRelative';
  static const serverPinRelative = 'server-pin';

  /// Shows the Secret Key again. A page over the tabs on phones.
  static const secretKey = '$settings/$secretKeyRelative';
  static const secretKeyRelative = 'secret-key';

  /// Turns on passkeys for websites. A page over the tabs on phones.
  static const passkeys = '$settings/$passkeysRelative';
  static const passkeysRelative = 'passkeys';

  /// Pages of their own on iOS. Elsewhere they are dialogs.
  static const autoLock = '$settings/$autoLockRelative';
  static const autoLockRelative = 'auto-lock';
  static const clearClipboard = '$settings/$clearClipboardRelative';
  static const clearClipboardRelative = 'clear-clipboard';
  static const theme = '$settings/$themeRelative';
  static const themeRelative = 'theme';
  static const licenses = '$settings/$licensesRelative';
  static const licensesRelative = 'licenses';
}
