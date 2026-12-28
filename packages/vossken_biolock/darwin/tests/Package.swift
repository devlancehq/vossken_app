// swift-tools-version: 5.9
// Unit tests for BioVault.swift (Foundation + Security + CryptoKit + LocalAuthentication). The
// source is a symlink to the plugin's file, so there is one copy. Run:
//   swift test --package-path packages/vossken_biolock/darwin/tests        (macOS)
//   cd packages/vossken_biolock/darwin/tests && xcodebuild test -scheme BioVault \
//     -destination 'platform=iOS Simulator,name=iPhone 16 Pro'                   (iOS simulator)
// These check the plaintext format, the query rules and the error mapping. The Secure Enclave
// and the prompt need a device with Face ID / Touch ID (manual test, see the README).
import PackageDescription

let package = Package(
  name: "BioVault",
  platforms: [.iOS("15.0"), .macOS("12.0")],
  products: [.library(name: "BioVault", targets: ["BioVault"])],
  targets: [
    .target(name: "BioVault"),
    .testTarget(name: "BioVaultTests", dependencies: ["BioVault"]),
  ]
)
