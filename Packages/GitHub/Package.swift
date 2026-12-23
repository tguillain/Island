// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "GitHub",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "GitHub", targets: ["GitHub"]),
    ],
    dependencies: [
        .package(path: "../IslandUI"),
    ],
    targets: [
        .target(name: "GitHub", dependencies: ["IslandUI"]),
        .testTarget(name: "GitHubTests", dependencies: ["GitHub"]),
    ]
)
