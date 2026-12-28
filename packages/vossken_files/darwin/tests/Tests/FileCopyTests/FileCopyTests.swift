import FileCopy
import Foundation
import XCTest

final class FileCopyTests: XCTestCase {
  private var dir: URL!

  override func setUpWithError() throws {
    dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: false)
  }

  override func tearDownWithError() throws {
    try? FileManager.default.removeItem(at: dir)
  }

  private func file(_ name: String, bytes: Int) throws -> URL {
    let url = dir.appendingPathComponent(name)
    try Data((0..<bytes).map { UInt8($0 % 251) }).write(to: url)
    return url
  }

  func testCopiesUpToTheLimitExactlyAndReplaces() throws {
    let source = try file("src", bytes: 200_000)
    let target = dir.appendingPathComponent("dst")
    try Data(repeating: 9, count: 500_000).write(to: target)  // longer old file: truncated
    try FileCopy.copy(from: source, to: target, maxBytes: 200_000)
    XCTAssertEqual(try Data(contentsOf: target), try Data(contentsOf: source))
  }

  func testTooLargeLeavesNothing() throws {
    let source = try file("src", bytes: 1001)
    let target = dir.appendingPathComponent("dst")
    XCTAssertThrowsError(try FileCopy.copy(from: source, to: target, maxBytes: 1000)) {
      XCTAssertEqual($0 as? FileCopyError, .tooLarge)
    }
    XCTAssertFalse(FileManager.default.fileExists(atPath: target.path))
  }

  func testMissingSourceFails() {
    XCTAssertThrowsError(
      try FileCopy.copy(
        from: dir.appendingPathComponent("nope"), to: dir.appendingPathComponent("dst"),
        maxBytes: 10)
    ) { XCTAssertEqual($0 as? FileCopyError, .failed) }
  }

  func testCopyInUsesTheFixedNameNeverThePickedOne() throws {
    let picked = try file("evil name.vossken", bytes: 10)
    let inbox = dir.appendingPathComponent("import")
    try FileManager.default.createDirectory(at: inbox, withIntermediateDirectories: false)
    let copy = try FileCopy.copyIn(from: picked, directory: inbox, maxBytes: 100)
    XCTAssertEqual(copy.deletingLastPathComponent().standardizedFileURL, inbox.standardizedFileURL)
    XCTAssertEqual(copy.lastPathComponent, FileCopy.pickedName)
  }

  func testCopyInNeedsAnExistingDirectory() throws {
    let picked = try file("p", bytes: 1)
    XCTAssertThrowsError(
      try FileCopy.copyIn(from: picked, directory: dir.appendingPathComponent("missing"), maxBytes: 9))
  }

  func testSafeNameDropsPaths() {
    XCTAssertEqual(FileCopy.safeName("vossken-backup-2026-11-30.vossken"), "vossken-backup-2026-11-30.vossken")
    XCTAssertEqual(FileCopy.safeName("../../etc/passwd"), "passwd")
    XCTAssertEqual(FileCopy.safeName(".."), "backup")
    XCTAssertEqual(FileCopy.safeName(""), "backup")
  }
}
