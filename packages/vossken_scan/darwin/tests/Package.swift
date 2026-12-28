// swift-tools-version: 5.9
// Unit tests for ScanFilter.swift (Foundation only). The source is a symlink to the plugin's
// file, so there is one copy. Run:
//   swift test --package-path packages/vossken_scan/darwin/tests          (macOS)
import PackageDescription

let package = Package(
  name: "ScanFilter",
  platforms: [.iOS("15.0"), .macOS("12.0")],
  products: [.library(name: "ScanFilter", targets: ["ScanFilter"])],
  targets: [
    .target(name: "ScanFilter"),
    .testTarget(name: "ScanFilterTests", dependencies: ["ScanFilter"]),
  ]
)
