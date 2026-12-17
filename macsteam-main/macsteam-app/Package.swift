// swift-tools-version: 6.2
import Foundation
import PackageDescription

let package = Package(
    name: "MacsteamApp",
    platforms: [.macOS(.v26)],
    dependencies: [
        .package(url: "https://github.com/sparkle-project/Sparkle", exact: "2.10.0"),
        .package(name: "MacSteamComponents", path: "../.."),
        .package(path: "../../glass-ui"),
        .package(path: "../../onlinefix"),
        .package(path: "../../vendor/cloudredirect/ui-macos"),
        .package(path: "../../vendor/cloudredirect/ui-macos/swift-app"),
    ],
    targets: [
        .executableTarget(
            name: "MacsteamApp",
            dependencies: [
                .product(name: "Sparkle", package: "Sparkle"),
                .product(name: "GlassUI", package: "glass-ui"),
                .product(name: "OnlineFixApp", package: "onlinefix"),
                .product(name: "CloudRedirectSupport", package: "ui-macos"),
                .product(name: "CloudRedirectUI", package: "swift-app"),
                .product(name: "NotProtonCore", package: "MacSteamComponents"),
                .product(name: "MacGameFixCore", package: "MacSteamComponents"),
            ],
            path: "Sources/MacsteamApp",
            resources: [.copy("Resources/hubcap-store.js")]
        )
    ]
)
