// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TagSuggester",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "TagSuggester",
            targets: ["TagSuggester"]),
    ],
    targets: [
        .target(
            name: "TagSuggester",
            dependencies: []),
        .testTarget(
            name: "TagSuggesterTests",
            dependencies: ["TagSuggester"]),
    ]
)
