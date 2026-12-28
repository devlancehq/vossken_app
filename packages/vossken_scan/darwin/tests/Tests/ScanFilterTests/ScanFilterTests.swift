import XCTest

@testable import ScanFilter

final class ScanFilterTests: XCTestCase {
  func testTextUpToTheLimitIsHandedBack() {
    let link = "vossken://server?url=https%3A%2F%2Fvault.example.org"
    XCTAssertEqual(ScanFilter.check(link), .text(link))
    let full = String(repeating: "a", count: ScanFilter.maxBytes)
    XCTAssertEqual(ScanFilter.check(full), .text(full))
  }

  func testOverTheLimitIsRefused() {
    XCTAssertEqual(ScanFilter.check(String(repeating: "a", count: 2049)), .tooLarge)
  }

  func testTheLimitCountsUtf8Bytes() {
    // 1025 × "é" = 2050 bytes but only 1025 characters.
    XCTAssertEqual(ScanFilter.check(String(repeating: "é", count: 1025)), .tooLarge)
    XCTAssertEqual(
      ScanFilter.check(String(repeating: "é", count: 1024)),
      .text(String(repeating: "é", count: 1024)))
  }
}
