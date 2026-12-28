// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "NotchPomo",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "NotchPomo", targets: ["NotchPomo"])
    ],
    targets: [
        .executableTarget(
            name: "NotchPomo",
            path: "Sources/NotchPomo",
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("SwiftUI")
            ]
        )
    ]
)
