// swift-tools-version: 6.0
import PackageDescription

// The Weltsensation tournament logic (round-robin model, multi-iPad sync, and the
// per-game save store), split out of the Tavli app so `swift test` covers it. It
// depends on the base game engine, consumed from the `tavli` submodule.
let package = Package(
    name: "WeltsensationKit",
    platforms: [.macOS(.v14), .iOS(.v17)],
    products: [
        .library(name: "WeltsensationKit", targets: ["WeltsensationKit"]),
    ],
    dependencies: [
        .package(path: "../../tavli/ios/TavliEngine"),
    ],
    targets: [
        .target(
            name: "WeltsensationKit",
            dependencies: [.product(name: "TavliEngine", package: "TavliEngine")],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "WeltsensationKitTests",
            dependencies: [
                "WeltsensationKit",
                .product(name: "TavliEngine", package: "TavliEngine"),
            ],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
    ]
)
