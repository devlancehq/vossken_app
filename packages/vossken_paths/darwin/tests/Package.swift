// swift-tools-version: 5.9
// Unit tests for VaultDirectory.swift (Foundation only). The source is a symlink to the
// plugin's file, so there is one copy. Run:
//   swift test --package-path packages/vossken_paths/darwin/tests          (macOS)
//   cd packages/vossken_paths/darwin/tests && xcodebuild test -scheme VaultDirectory \
//     -destination 'platform=iOS Simulator,name=iPhone 16 Pro'                    (iOS simulator)
import PackageDescription

let package = Package(
  name: "VaultDirectory",
  platforms: [.iOS("15.0"), .macOS("12.0")],
  products: [.library(name: "VaultDirectory", targets: ["VaultDirectory"])],
  targets: [
    .target(name: "VaultDirectory"),
    .testTarget(name: "VaultDirectoryTests", dependencies: ["VaultDirectory"]),
  ]
)
