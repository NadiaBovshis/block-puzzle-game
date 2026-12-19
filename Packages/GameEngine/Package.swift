// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "GameEngine",
    // macOS is listed only so that `swift test` runs without a simulator.
    platforms: [.iOS(.v18), .macOS(.v15)],
    products: [
        .library(name: "GameEngine", targets: ["GameEngine"])
    ],
    targets: [
        .target(name: "GameEngine"),
        .testTarget(name: "GameEngineTests", dependencies: ["GameEngine"])
    ],
    swiftLanguageModes: [.v6]
)
