// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MacVideoEditor",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "MacVideoEditor",
            path: "Sources/MacVideoEditor",
            swiftSettings: [
                // Use Swift 5 language mode to avoid strict Sendable checking
                // while keeping full async/await support.
                // TODO: migrate to Swift 6 strict concurrency in a future iteration.
                .swiftLanguageMode(.v5)
            ]
        )
    ]
)
