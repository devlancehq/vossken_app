import XCTest

@testable import ProviderExtension

final class ProviderExtensionTests: XCTestCase {
  private var plugIns: URL!

  override func setUpWithError() throws {
    plugIns = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString, isDirectory: true)
    try FileManager.default.createDirectory(at: plugIns, withIntermediateDirectories: true)
  }

  override func tearDownWithError() throws {
    try FileManager.default.removeItem(at: plugIns)
  }

  private func add(point: String, passkeys: Bool? = nil, exchange: Bool = false) throws {
    let bundle = plugIns.appendingPathComponent("Test.appex", isDirectory: true)
    #if os(macOS)
      let folder = bundle.appendingPathComponent("Contents", isDirectory: true)
    #else
      let folder = bundle
    #endif
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    var info: [String: Any] = ["NSExtensionPointIdentifier": point]
    if let passkeys {
      info["NSExtensionAttributes"] = [
        "ASCredentialProviderExtensionCapabilities": [
          "ProvidesPasskeys": passkeys, "SupportsCredentialExchange": exchange,
        ]
      ]
    }
    let plist: [String: Any] = [
      "CFBundleIdentifier": "test.\(UUID().uuidString)", "NSExtension": info,
    ]
    try PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0)
      .write(to: folder.appendingPathComponent("Info.plist"))
  }

  func testNoExtension() {
    XCTAssertNil(ProviderExtension.find(in: plugIns))
    XCTAssertNil(ProviderExtension.find(in: nil))
  }

  func testAnotherKindOfExtension() throws {
    try add(point: "com.apple.widgetkit-extension")
    XCTAssertNil(ProviderExtension.find(in: plugIns))
  }

  func testPasskeysNeedTheCapability() throws {
    try add(point: ProviderExtension.extensionPoint)
    XCTAssertEqual(ProviderExtension.find(in: plugIns)?.providesPasskeys, false)
  }

  func testReceivesCredentials() throws {
    try add(point: ProviderExtension.extensionPoint, passkeys: true, exchange: true)
    XCTAssertEqual(ProviderExtension.find(in: plugIns)?.receivesCredentials, true)
  }

  func testDoesNotReceiveWithoutTheCapability() throws {
    try add(point: ProviderExtension.extensionPoint, passkeys: true)
    XCTAssertEqual(ProviderExtension.find(in: plugIns)?.receivesCredentials, false)
  }

  func testProvidesPasskeys() throws {
    try add(point: ProviderExtension.extensionPoint, passkeys: true)
    XCTAssertEqual(ProviderExtension.find(in: plugIns)?.providesPasskeys, true)
  }
}
