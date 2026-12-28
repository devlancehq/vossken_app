// swift-tools-version: 5.9
// Unit tests for FileCopy.swift (Foundation only). The source is a symlink to the plugin's
// file, so there is one copy. Run:
//   swift test --package-path packages/vossken_files/darwin/tests          (macOS)
import PackageDescription

let package = Package(
  name: "FileCopy",
  platforms: [.iOS("15.0"), .macOS("12.0")],
  products: [.library(name: "FileCopy", targets: ["FileCopy"])],
  targets: [
    .target(name: "FileCopy"),
    .testTarget(name: "FileCopyTests", dependencies: ["FileCopy"]),
  ]
)
