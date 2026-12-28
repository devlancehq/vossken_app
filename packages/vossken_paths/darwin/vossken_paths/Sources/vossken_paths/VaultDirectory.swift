// Sets up the vault directory, without Flutter so it can be tested on its own.
//
// Backup exclusion and, on iOS, file protection are applied on every call and
// read back. The protection class isn't `.complete`, because SQLite has to
// write its log while the device is locked. The simulator has no file
// protection, so there it isn't read back.
import Foundation

public enum VaultDirectory {
  public enum SetupError: Error, Equatable {
    case notProtected
    case backupNotExcluded
  }

  /// Name of the vault directory inside the App Group container.
  public static let relativePath = "Library/Application Support/Vault"

  public static var isSimulator: Bool {
    #if targetEnvironment(simulator)
      return true
    #else
      return false
    #endif
  }

  /// Creates [dir] if needed, then (re)applies and reads back the backup exclusion and, on
  /// iOS devices, the protection class. Throws if anything is not as required.
  @discardableResult
  public static func prepare(_ dir: URL) throws -> URL {
    let fm = FileManager.default
    #if os(iOS)
      let protection: [FileAttributeKey: Any] = [
        .protectionKey: FileProtectionType.completeUntilFirstUserAuthentication
      ]
      try fm.createDirectory(at: dir, withIntermediateDirectories: true, attributes: protection)
      try fm.setAttributes(protection, ofItemAtPath: dir.path)
      if !isSimulator {
        guard protectionClass(of: dir) == FileProtectionType.completeUntilFirstUserAuthentication.rawValue
        else { throw SetupError.notProtected }
      }
    #else
      try fm.createDirectory(at: dir, withIntermediateDirectories: true)
    #endif

    var url = dir
    var values = URLResourceValues()
    values.isExcludedFromBackup = true
    try url.setResourceValues(values)
    guard try isExcludedFromBackup(dir) else { throw SetupError.backupNotExcluded }
    return url
  }

  /// Fresh read (no cached resource values).
  public static func isExcludedFromBackup(_ dir: URL) throws -> Bool {
    var url = dir
    url.removeAllCachedResourceValues()
    return try url.resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup == true
  }

  /// iOS: raw FileProtectionType of [dir] as the OS reports it; nil if none (macOS, simulator).
  public static func protectionClass(of dir: URL) -> String? {
    #if os(iOS)
      let attrs = try? FileManager.default.attributesOfItem(atPath: dir.path)
      return (attrs?[.protectionKey] as? FileProtectionType)?.rawValue
    #else
      return nil
    #endif
  }
}
