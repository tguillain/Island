// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "GitHub",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "GitHub", targets: ["GitHub"]),
    ],
    targets: [
        .target(name: "GitHub"),
        .testTarget(name: "GitHubTests", dependencies: ["GitHub"]),
    ]
)
