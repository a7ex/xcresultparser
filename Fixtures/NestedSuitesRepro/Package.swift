// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "NestedSuitesRepro",
    platforms: [.macOS(.v14)],
    products: [.library(name: "NestedSuitesRepro", targets: ["NestedSuitesRepro"])],
    targets: [
        .target(name: "NestedSuitesRepro"),
        .testTarget(name: "NestedSuitesReproTests", dependencies: ["NestedSuitesRepro"])
    ]
)
