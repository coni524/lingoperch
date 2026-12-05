// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "LingoPerch",
    platforms: [.macOS("27.0")],
    targets: [
        .executableTarget(
            name: "LingoPerch",
            path: "Sources/LingoPerch",
            swiftSettings: [.swiftLanguageMode(.v5)]
        )
    ]
)
