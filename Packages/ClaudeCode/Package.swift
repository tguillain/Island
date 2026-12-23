// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ClaudeCode",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "ClaudeCode", targets: ["ClaudeCode"]),
    ],
    dependencies: [
        .package(path: "../IslandUI"),
    ],
    targets: [
        .target(name: "ClaudeCode", dependencies: ["IslandUI"]),
        .testTarget(name: "ClaudeCodeTests", dependencies: ["ClaudeCode"]),
    ]
)
