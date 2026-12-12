// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "Tonvakt",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "Tonvakt"),
        .testTarget(name: "TonvaktTests", dependencies: ["Tonvakt"])
    ]
)
