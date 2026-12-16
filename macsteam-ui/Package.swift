// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "MacSteam",
    platforms: [.macOS(.v26)],
    dependencies: [.package(name: "MacSteamComponents", path: "..")],
    targets: [
        .executableTarget(
            name: "MacSteam",
            dependencies: [.product(name: "MacSteamCore", package: "MacSteamComponents"), .product(name: "NotProtonCore", package: "MacSteamComponents"), .product(name: "MacGameFixCore", package: "MacSteamComponents")],
            path: "Sources/MacSteam",
            swiftSettings: [.defaultIsolation(MainActor.self)]
        )
    ]
)
