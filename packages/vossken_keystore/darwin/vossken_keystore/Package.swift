// swift-tools-version: 5.9
import PackageDescription

let package = Package(
  name: "vossken_keystore",
  platforms: [
    .iOS("15.0"),
    .macOS("10.15"),
  ],
  products: [
    .library(name: "vossken-keystore", targets: ["vossken_keystore"])
  ],
  dependencies: [
    .package(name: "FlutterFramework", path: "../FlutterFramework")
  ],
  targets: [
    .target(
      name: "vossken_keystore",
      dependencies: [
        .product(name: "FlutterFramework", package: "FlutterFramework")
      ],
      resources: [
        .process("PrivacyInfo.xcprivacy")
      ]
    )
  ]
)
