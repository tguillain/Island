// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "AppleMusic",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "AppleMusic", targets: ["AppleMusic"]),
    ],
    targets: [
        .target(name: "AppleMusic"),
        .testTarget(name: "AppleMusicTests", dependencies: ["AppleMusic"]),
    ]
)
