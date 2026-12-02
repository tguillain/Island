// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MediaKeys",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "MediaKeys", targets: ["MediaKeys"]),
    ],
    targets: [
        .target(name: "MediaKeys"),
        .testTarget(name: "MediaKeysTests", dependencies: ["MediaKeys"]),
    ]
)
