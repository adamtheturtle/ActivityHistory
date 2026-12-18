// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "ActivityHistory",
    platforms: [.macOS(.v13), .iOS(.v16), .tvOS(.v16), .watchOS(.v9), .visionOS(.v1)],
    products: [.library(name: "ActivityHistory", targets: ["ActivityHistory"])],
    targets: [
        .target(name: "ActivityHistory"),
        .testTarget(name: "ActivityHistoryTests", dependencies: ["ActivityHistory"])
    ]
)
