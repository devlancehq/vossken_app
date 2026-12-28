// swift-tools-version: 5.9
// The AutoFill extension's code. It doesn't depend on Flutter, which would need
// too much memory there. The files in Vault/ that belong to other plugins are
// links. Run the tests with `swift test`.
import PackageDescription

let package = Package(
  name: "VosskenProvider",
  defaultLocalization: "en",
  platforms: [.iOS(.v17), .macOS(.v14)],
  products: [.library(name: "VosskenProvider", targets: ["VosskenProvider"])],
  targets: [
    .target(name: "VosskenProvider", resources: [.process("Resources")]),
    .testTarget(name: "VosskenProviderTests", dependencies: ["VosskenProvider"]),
  ]
)
