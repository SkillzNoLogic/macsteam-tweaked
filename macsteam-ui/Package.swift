// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "MacSteam",
    platforms: [.macOS(.v26)],
    dependencies: [.package(url: "https://github.com/sparkle-project/Sparkle", exact: "2.10.0"), .package(name: "MacSteamComponents", path: "..")],
    targets: [
        .executableTarget(
            name: "MacSteam",
            dependencies: [.product(name: "Sparkle", package: "Sparkle"), .product(name: "MacSteamCore", package: "MacSteamComponents"), .product(name: "NotProtonCore", package: "MacSteamComponents"), .product(name: "MacGameFixCore", package: "MacSteamComponents")],
            path: "Sources/MacSteam",
            swiftSettings: [.defaultIsolation(MainActor.self)]
        )
    ]
)
