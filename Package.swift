// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "search",
    platforms: [.macOS(.v27), .iOS(.v27), .tvOS(.v27), .watchOS(.v27), .visionOS(.v27)],
    products: [
        .library(name: "Search", targets: ["Search"]),
        .library(name: "Search Test Support", targets: ["Search Test Support"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/random", branch: "main"),
    ],
    targets: [
        .target(name: "Search", dependencies: [.product(name: "Cardinal", package: "cardinal")]),
        .target(name: "Search Test Support", dependencies: [.target(name: "Search")], path: "Tests/Support"),
        .testTarget(
            name: "Search Tests",
            dependencies: [
                .target(name: "Search"),
                .target(name: "Search Test Support"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Random", package: "random"),
            ],
            path: "Tests/Search Tests"
        ),
    ],
    swiftLanguageModes: [.v6]
)
for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
