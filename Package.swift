// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MacVideoEditor",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "MacVideoEditor",
            path: "Sources/MacVideoEditor"
        )
    ]
)
