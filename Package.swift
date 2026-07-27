// swift-tools-version: 6.0
import PackageDescription

let package = Package(
  name: "CapswitchCore",
  platforms: [
    .macOS(.v14)
  ],
  products: [
    .library(name: "CapswitchCore", targets: ["CapswitchCore"])
  ],
  targets: [
    .target(
      name: "CapswitchHID",
      publicHeadersPath: "include",
      linkerSettings: [
        .linkedFramework("CoreFoundation"),
        .linkedFramework("IOKit"),
      ]
    ),
    .target(
      name: "CapswitchCore",
      dependencies: ["CapswitchHID"],
      linkerSettings: [
        .linkedFramework("AppKit"),
        .linkedFramework("ApplicationServices"),
        .linkedFramework("Carbon"),
        .linkedFramework("CoreAudio"),
        .linkedFramework("IOKit"),
        .linkedFramework("SwiftUI"),
      ]
    ),
    .testTarget(
      name: "CapswitchCoreTests",
      dependencies: ["CapswitchCore"]
    ),
  ],
  swiftLanguageModes: [.v5]
)
