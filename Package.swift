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
        .library(name: "NodeFinderCore", targets: ["NodeFinderCore"]),
        .library(name: "NodeFinderModels", targets: ["NodeFinderModels"]),
        .library(name: "NodeFinderImport", targets: ["NodeFinderImport"])
    ],
    dependencies: [
        .package(url: "https://github.com/CoreOffice/CoreXLSX.git", exact: "0.14.2")
    ],
    targets: [
        .target(
            name: "NodeFinderCore",
            path: "Sources/NodeFinderCore",
            swiftSettings: swiftSettings
        ),
        .target(
            name: "NodeFinderModels",
            dependencies: ["NodeFinderCore"],
            path: "Sources/NodeFinderModels",
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "NodeFinderCoreTests",
            dependencies: ["NodeFinderCore"],
            path: "Tests/NodeFinderCoreTests",
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "NodeFinderModelsTests",
            dependencies: ["NodeFinderModels", "NodeFinderCore"],
            path: "Tests/NodeFinderModelsTests",
            swiftSettings: swiftSettings
        ),
        .target(
            name: "NodeFinderImport",
            dependencies: [
                "NodeFinderCore",
                .product(name: "CoreXLSX", package: "CoreXLSX")
            ],
            path: "Sources/NodeFinderImport",
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "NodeFinderImportTests",
            dependencies: ["NodeFinderImport", "NodeFinderCore"],
            path: "Tests/NodeFinderImportTests",
            swiftSettings: swiftSettings
        )
    ]
)
