import Foundation
import Testing

@testable import VaultDirectory

struct VaultDirectoryTests {
  private func freshDir() -> URL {
    FileManager.default.temporaryDirectory
      .appendingPathComponent("vossken-test-\(UUID().uuidString)", isDirectory: true)
      .appendingPathComponent("Vault", isDirectory: true)
  }

  @Test func createsDirectoryExcludedFromBackup() throws {
    let dir = try VaultDirectory.prepare(freshDir())
    defer { try? FileManager.default.removeItem(at: dir.deletingLastPathComponent()) }

    var isDir: ObjCBool = false
    #expect(FileManager.default.fileExists(atPath: dir.path, isDirectory: &isDir))
    #expect(isDir.boolValue)
    #expect(try VaultDirectory.isExcludedFromBackup(dir))
  }

  @Test func reappliesBackupExclusionOnEveryOpen() throws {
    var dir = try VaultDirectory.prepare(freshDir())
    defer { try? FileManager.default.removeItem(at: dir.deletingLastPathComponent()) }

    // Something cleared the flag (a restore, a user tool): the next open sets it again.
    var off = URLResourceValues()
    off.isExcludedFromBackup = false
    try dir.setResourceValues(off)
    #expect(try !VaultDirectory.isExcludedFromBackup(dir))

    try VaultDirectory.prepare(dir)
    #expect(try VaultDirectory.isExcludedFromBackup(dir))
  }

  @Test func failsClosedWhenDirectoryCannotBeCreated() throws {
    // A regular file where the directory should be: prepare must throw, not fall back.
    let parent = freshDir().deletingLastPathComponent()
    try FileManager.default.createDirectory(at: parent, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: parent) }
    let blocker = parent.appendingPathComponent("Vault")
    #expect(FileManager.default.createFile(atPath: blocker.path, contents: Data()))
    #expect(throws: (any Error).self) { try VaultDirectory.prepare(blocker) }
  }

  #if os(iOS)
    @Test(.enabled(if: !VaultDirectory.isSimulator, "iOS Simulator has no Data Protection"))
    func iosDeviceProtectionIsCompleteUntilFirstUserAuthentication() throws {
      let dir = try VaultDirectory.prepare(freshDir())
      defer { try? FileManager.default.removeItem(at: dir.deletingLastPathComponent()) }
      #expect(
        VaultDirectory.protectionClass(of: dir)
          == FileProtectionType.completeUntilFirstUserAuthentication.rawValue)
    }
  #endif
}
