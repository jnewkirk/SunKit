// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "SunKit",
    platforms: [.macOS(.v12), .iOS(.v17)],
    products: [
        .library(
            name: "SunKit",
            targets: ["SunKit"]),
    ],
    dependencies: [
        .package(url: "https://github.com/onekiloparsec/SwiftAA", from: "3.0.1")
    ],
    targets: [
        .target(
            name: "SunKit",
            dependencies: ["SwiftAA"]
        ),
        .testTarget(
            name: "SunKitTests",
            dependencies: ["SunKit", "SwiftAA"],
            resources: [.copy("TestData/testSolunarData.json"), .copy("TestData/locationDescriptors.json"), .copy("TestData/sunReference.json")]
        ),
    ]
)
