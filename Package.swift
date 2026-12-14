// swift-tools-version: 6.2

import PackageDescription

// Swift 6 with strict concurrency. Warnings fail the build via -warnings-as-errors.
let swiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v6)
]

let package = Package(
    name: "NodeFinderKit",
    platforms: [
        .macOS("15.0")
    ],
    products: [
        .library(name: "NodeFinderCore", targets: ["NodeFinderCore"])
    ],
    targets: [
        .target(
            name: "NodeFinderCore",
            path: "Sources/NodeFinderCore",
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "NodeFinderCoreTests",
            dependencies: ["NodeFinderCore"],
            path: "Tests/NodeFinderCoreTests",
            swiftSettings: swiftSettings
        )
    ]
)
