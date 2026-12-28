// swift-tools-version: 5.9
// Run with `swift test`. The source is a link to the plugin's own file.
import PackageDescription

let package = Package(
  name: "ProviderExtension",
  platforms: [.iOS("15.0"), .macOS("12.0")],
  products: [.library(name: "ProviderExtension", targets: ["ProviderExtension"])],
  targets: [
    .target(name: "ProviderExtension"),
    .testTarget(name: "ProviderExtensionTests", dependencies: ["ProviderExtension"]),
  ]
)
