// swift-tools-version: 5.9
// Unit tests for KeychainStore.swift (Foundation + Security only). The source is a symlink to
// the plugin's file, so there is one copy. Run:
//   swift test --package-path packages/vossken_keystore/darwin/tests        (macOS)
//   cd packages/vossken_keystore/darwin/tests && xcodebuild test -scheme KeychainStore \
//     -destination 'platform=iOS Simulator,name=iPhone 16 Pro'                    (iOS simulator)
// These tests check the query rules and error mapping only. A real Keychain round trip needs
// a signed app with the App Group entitlement: integration_test/keystore_test.dart.
import PackageDescription

let package = Package(
  name: "KeychainStore",
  platforms: [.iOS("15.0"), .macOS("12.0")],
  products: [.library(name: "KeychainStore", targets: ["KeychainStore"])],
  targets: [
    .target(name: "KeychainStore"),
    .testTarget(name: "KeychainStoreTests", dependencies: ["KeychainStore"]),
  ]
)
