// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "NotchPanel",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "NotchPanel", targets: ["NotchPanel"]),
    ],
    targets: [
        .target(name: "NotchPanel"),
        .testTarget(name: "NotchPanelTests", dependencies: ["NotchPanel"]),
    ]
)
