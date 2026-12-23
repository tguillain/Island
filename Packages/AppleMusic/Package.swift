// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "AppleMusic",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "AppleMusic", targets: ["AppleMusic"]),
    ],
    dependencies: [
        .package(path: "../IslandUI"),
    ],
    targets: [
        .target(name: "AppleMusic", dependencies: ["IslandUI"]),
        .testTarget(name: "AppleMusicTests", dependencies: ["AppleMusic"]),
    ]
)
