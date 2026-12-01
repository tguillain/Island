// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "LoopbackReceiver",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "LoopbackReceiver", targets: ["LoopbackReceiver"]),
    ],
    targets: [
        .target(name: "LoopbackReceiver"),
        .testTarget(name: "LoopbackReceiverTests", dependencies: ["LoopbackReceiver"]),
    ]
)
