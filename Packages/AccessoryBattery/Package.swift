// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "AccessoryBattery",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "AccessoryBattery", targets: ["AccessoryBattery"]),
    ],
    targets: [
        .target(name: "AccessoryBattery"),
        .testTarget(name: "AccessoryBatteryTests", dependencies: ["AccessoryBattery"]),
    ]
)
