// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "CryoUtility",
    defaultLocalization: "en",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
        .tvOS(.v17),
        .watchOS(.v10),
        .visionOS(.v1)
    ],
    products: [
        .library(name: "CryoCore", targets: ["CryoCore"]),
        .library(
            name: "CryoUtility",
            targets: ["CryoUtility"]
        )
    ],
    targets: [
        .target(name: "CryoCore"),
        .target(
            name: "CryoUtility",
            dependencies: ["CryoCore"],
            resources: [
                .process("Resources")
            ]
        ),
        .testTarget(
            name: "CryoUtilityTests",
            dependencies: ["CryoUtility"]
        )
    ]
)
