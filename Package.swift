// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "Tystnad",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "Tystnad"),
        .testTarget(name: "TystnadTests", dependencies: ["Tystnad"])
    ]
)
