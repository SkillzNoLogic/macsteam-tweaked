// swift-tools-version: 6.2
import PackageDescription
import Foundation
let package = Package(
    name: "MacSteamComponents",
    defaultLocalization: "en",
    platforms: [.macOS(.v26)],
    products: [
        .library(name: "MacSteamCore", targets: ["MacSteamCore"]),
        .library(name: "NotProtonCore", targets: ["NotProtonCore"]),
        .library(name: "MacGameFixCore", targets: ["MacGameFixCore"])
    ],
    dependencies: [
        .package(url: "https://github.com/sparkle-project/Sparkle", exact: "2.10.0"),
        .package(path: "glass-ui"),
        .package(path: "onlinefix"),
        .package(path: "vendor/cloudredirect/ui-macos"),
        .package(path: "vendor/cloudredirect/ui-macos/swift-app")
    ],
    targets: [
        .target(name: "MacSteamCore", dependencies: [
            .product(name: "Sparkle", package: "Sparkle"),
            .product(name: "GlassUI", package: "glass-ui"),
            .product(name: "OnlineFixApp", package: "onlinefix"),
            .product(name: "CloudRedirectSupport", package: "ui-macos"),
            .product(name: "CloudRedirectUI", package: "swift-app"),
            "NotProtonCore", "MacGameFixCore"
        ],
            path: "macsteam-main/macsteam-app/Sources/MacsteamApp", exclude: ["main.swift", "AppDelegate.swift"],
            resources: [.copy("Resources/hubcap-store.js")],
            swiftSettings: [.define("MACSTEAM_INTEGRATED"), .swiftLanguageMode(.v5)]),
        .target(name: "NotProtonCore", dependencies: [.product(name: "Sparkle", package: "Sparkle")],
            path: "NotProton-main/app/Sources/NotProtonApp",
            resources: try! FileManager.default.contentsOfDirectory(atPath: URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("NotProton-main/app/Sources/NotProtonApp/Resources").path).sorted().map { $0 == "Localization" ? .process("Resources/" + $0) : .copy("Resources/" + $0) },
            swiftSettings: [.define("MACSTEAM_INTEGRATED"), .swiftLanguageMode(.v6)]),
        .target(name: "MacGameFixCore", path: "MacGameFix-main/app",
            exclude: ["fans", "notproton-plugins", "AppIcon.icon"],
            sources: ["GamesReport.swift", "LibraryFolders.swift", "Core.swift", "Engine.swift", "GameMode.swift", "ShaderCache.swift", "Fans.swift", "PrefixRunner.swift", "ProcessorsRow.swift", "GeneralRows.swift", "NotProtonPlugins.swift", "NotProtonVersion.swift", "RowsByGame.swift", "Pad.swift", "PadTester.swift", "Probe.swift", "Automation.swift", "AppUpdate.swift", "MenuBar.swift", "Instructions.swift", "NativePort.swift", "NativeInstallers.swift", "MacGameFix.swift", "Integration.swift", "Embed.swift"],
            swiftSettings: [.define("MACSTEAM_INTEGRATED"), .swiftLanguageMode(.v5)],
            linkerSettings: [.linkedFramework("IOKit"), .linkedFramework("UserNotifications"), .linkedFramework("GameController"), .linkedFramework("AVFoundation"), .linkedFramework("CoreAudio"), .linkedFramework("AudioToolbox")])
    ]
)
