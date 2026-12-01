// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "AudioOutput",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "AudioOutput", targets: ["AudioOutput"]),
    ],
    targets: [
        .target(name: "AudioOutput"),
        .testTarget(name: "AudioOutputTests", dependencies: ["AudioOutput"]),
    ]
)
