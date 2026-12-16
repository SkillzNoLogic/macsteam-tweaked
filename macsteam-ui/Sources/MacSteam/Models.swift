import Foundation

// Plain view models. Every page starts with empty data — fill these from your own code.

nonisolated struct SteamGame: Identifiable, Hashable {
    var appID: Int
    var name: String
    var headerImageURL: URL? = nil
    var id: Int { appID }
}

nonisolated struct FixEntry: Identifiable, Hashable {
    var appID: Int
    var name: String
    var fixCount: Int
    var tags: [String]
    var headerImageURL: URL? = nil
    var id: Int { appID }
}

nonisolated struct InstalledApp: Identifiable, Hashable {
    var appID: Int
    var name: String
    var headerImageURL: URL? = nil
    var id: Int { appID }
}

nonisolated struct OnlineFixGame: Identifiable, Hashable {
    var appID: Int
    var name: String
    var patches: [String]
    var warning: String? = nil
    var headerImageURL: URL? = nil
    var id: Int { appID }
}

nonisolated struct CrossOverInstall: Identifiable, Hashable {
    var id = UUID()
    var name: String
    var build: String
    var version: String
    var path: String
    var runnerSize: String
    var templatesSize: String
}

nonisolated struct WinePrefix: Identifiable, Hashable {
    var id = UUID()
    var game: String
    var tool: String
    var appID: Int
    var library: String
    var privateSize: String
}

nonisolated struct PrefixBackup: Identifiable, Hashable {
    var id = UUID()
    var name: String
    var game: String
    var created: Date
    var size: String
}

nonisolated enum LuaSource: String, CaseIterable, Identifiable {
    case luaTools = "LuaTools"
    case hubcap = "Hubcap"
    var id: Self { self }
}

nonisolated enum CloudProvider: String, CaseIterable, Identifiable {
    case localStorage = "Local storage"
    case customFolder = "Custom folder"
    case googleDrive = "Google Drive"
    case oneDrive = "OneDrive"
    case cloudflareR2 = "Cloudflare R2"
    case s3Compatible = "S3-compatible"

    var id: Self { self }

    /// Cloud accounts vs. folders on this Mac — used to split the menu.
    var isLocal: Bool { self == .localStorage || self == .customFolder }

    var summary: String {
        switch self {
        case .localStorage: "Saves are kept on this Mac."
        case .customFolder: "Saves are kept in a folder you choose."
        case .googleDrive, .oneDrive: "Saves sync to your \(rawValue) account."
        case .cloudflareR2, .s3Compatible: "Saves sync to your \(rawValue) bucket."
        }
    }

    var setupTitle: String {
        switch self {
        case .localStorage: "Show Folder"
        case .customFolder: "Choose Folder…"
        default: "Set Up \(rawValue)…"
        }
    }
}
