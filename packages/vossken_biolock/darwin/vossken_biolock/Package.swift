// swift-tools-version: 5.9
import PackageDescription

let package = Package(
  name: "vossken_biolock",
  platforms: [
    .iOS("15.0"),
    .macOS("10.15"),
  ],
  products: [
    .library(name: "vossken-biolock", targets: ["vossken_biolock"])
  ],
  dependencies: [
    .package(name: "FlutterFramework", path: "../FlutterFramework")
  ],
  targets: [
    .target(
      name: "vossken_biolock",
      dependencies: [
        .product(name: "FlutterFramework", package: "FlutterFramework")
      ],
      resources: [
        .process("PrivacyInfo.xcprivacy")
      ]
    )
  ]
)
