// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "HotKeys",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "HotKeys", targets: ["HotKeys"]),
    ],
    targets: [
        .target(name: "HotKeys"),
        .testTarget(name: "HotKeysTests", dependencies: ["HotKeys"]),
    ]
)
