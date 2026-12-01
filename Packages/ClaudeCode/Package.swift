// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ClaudeCode",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "ClaudeCode", targets: ["ClaudeCode"]),
    ],
    targets: [
        .target(name: "ClaudeCode"),
        .testTarget(name: "ClaudeCodeTests", dependencies: ["ClaudeCode"]),
    ]
)
