// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "PowerSource",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "PowerSource", targets: ["PowerSource"]),
    ],
    targets: [
        .target(name: "PowerSource"),
        .testTarget(name: "PowerSourceTests", dependencies: ["PowerSource"]),
    ]
)
