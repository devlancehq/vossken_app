import XCTest

@testable import VosskenProvider

final class ItemTextsTests: XCTestCase {
  func testLetters() {
    XCTAssertEqual(ItemTexts.letters("GitHub"), "GI")
    XCTAssertEqual(ItemTexts.letters("my bank account"), "MB")
    XCTAssertEqual(ItemTexts.letters("(1st) – élan"), "1É")
    XCTAssertEqual(ItemTexts.letters("x"), "X")
    XCTAssertNil(ItemTexts.letters("–  !"))
    XCTAssertNil(ItemTexts.letters(""))
  }

  func testSearch() {
    let items = [
      item("1", "GitHub", username: "anna", location: "Work"),
      item("2", "Bank", username: "", location: "Home"),
    ]
    XCTAssertEqual(ItemTexts.search(items, "work git").map(\.id), ["1"])
    XCTAssertEqual(ItemTexts.search(items, " ").count, 2)
    XCTAssertEqual(ItemTexts.search(items, "git home"), [])
  }

  func testBase64url() {
    let data = Data([0xFB, 0xFF, 0x01, 0x02])
    XCTAssertEqual(data.base64url, "-_8BAg")
    XCTAssertEqual(Data(base64url: "-_8BAg"), data)
  }

  private func item(_ id: String, _ name: String, username: String, location: String) -> VaultItem {
    VaultItem(
      id: id, rev: "", name: name, username: username, location: [location], matches: false, website: "",
      hasCode: false, reason: "")
  }
}
