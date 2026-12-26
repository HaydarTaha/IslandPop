// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "IslandPop",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "IslandPop", targets: ["IslandPop"])
    ],
    targets: [
        .target(name: "IslandPop"),
        .testTarget(name: "IslandPopTests", dependencies: ["IslandPop"]),
    ]
)
