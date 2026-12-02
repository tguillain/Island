// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "DisplayBrightness",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "DisplayBrightness", targets: ["DisplayBrightness"]),
    ],
    targets: [
        .target(name: "DisplayBrightness"),
        .testTarget(name: "DisplayBrightnessTests", dependencies: ["DisplayBrightness"]),
    ]
)
