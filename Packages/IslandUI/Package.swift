// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "IslandUI",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "IslandUI", targets: ["IslandUI"]),
    ],
    targets: [
        .target(name: "IslandUI"),
        .testTarget(name: "IslandUITests", dependencies: ["IslandUI"]),
    ]
)
