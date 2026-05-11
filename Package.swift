// swift-tools-version: 6.3
import PackageDescription

let package = Package(
    name: "AuditKit",
    platforms: [
        .macOS(.v26),
        .iOS(.v26),
        .visionOS(.v26)
    ],
    products: [
        .library(
            name: "AuditKit",
            targets: ["AuditKit"]
        )
    ],
    targets: [
        .target(
            name: "AuditKit"
        ),
        .testTarget(
            name: "AuditKitTests",
            dependencies: ["AuditKit"]
        )
    ]
)
