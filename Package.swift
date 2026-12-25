// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "LoopPointer",
    platforms: [.macOS(.v13)],
    targets: [
        .target(name: "LoopCore"),
        .executableTarget(name: "LoopPointer", dependencies: ["LoopCore"]),
        .testTarget(name: "LoopCoreTests", dependencies: ["LoopCore"]),
    ]
)
