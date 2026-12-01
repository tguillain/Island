// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "FileShelf",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "FileShelf", targets: ["FileShelf"]),
    ],
    targets: [
        .target(name: "FileShelf"),
        .testTarget(name: "FileShelfTests", dependencies: ["FileShelf"]),
    ]
)
