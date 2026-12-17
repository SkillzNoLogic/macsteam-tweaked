import AppKit
import OnlineFixApp
import SwiftUI

public enum MacSteamPage: String, Sendable {
    case store, fixes, importApps, apps
    case myGames, addGames
    case install, repair, settings, cloudSaves
}

/// Public surface the unified shell uses to host macSteam's pages and background services.
@MainActor
public enum MacSteamIntegration {
    static let store: ConfigStore = {
        let store = ConfigStore()
        store.load()
        return store
    }()

    static let pages: PageControllers = {
        let controllers = PageControllers(store: store)
        return controllers
    }()

    private static var started = false

    /// Call once when the unified app finishes launching.
    public static func start() {
        guard !started else { return }
        started = true
        HubcapStoreBridge.registerExecutable()
        ComponentUpdater.shared.start()
        installOnlineFixRouting()
        SteamInstaller.ensureClientBridge()
        Task { @MainActor in
            _ = SteamInstaller.repairIfReplaced()
            await LaunchOptionsRepair.run()
        }
    }

    /// The OnlineFix Manager owns the routing macSteam's dylib applies at a game's
    /// launch: its list and toggles are copied into config.yaml whenever they change.
    private static func installOnlineFixRouting() {
        OnlineFixRouting.didChange = { entries in
            var probe = store.config
            guard OnlineFixRoutingBridge.merge(entries, into: &probe) else { return }
            try? store.mutate { cfg in
                _ = OnlineFixRoutingBridge.merge(entries, into: &cfg)
            }
        }
        OnlineFixLaunchBridge.writer = { appID, assignments in
            await OnlineFixLaunchOptions.apply(appID: appID, assignments: assignments)
        }
        OnlineFixLaunchBridge.ensurer = { appID, assignments in
            await OnlineFixLaunchOptions.ensure(appID: appID, assignments: assignments)
        }
        OnlineFixLaunchBridge.clearer = { appID, assignments in
            await OnlineFixLaunchOptions.clear(appID: appID, assignments: assignments)
        }
        OnlineFixEmbed.pushRouting()
    }

    /// Runs macSteam's command-line helper modes. Returns true when the process was handled.
    public static func handleCommand() -> Bool {
        let args = CommandLine.arguments
        if args.contains("--hubcap-store-bridge") {
            let bridge = HubcapStoreBridge()
            Task { await bridge.run(); exit(EXIT_SUCCESS) }
            dispatchMain()
        }
        if args.contains("--install-cloud-redirect") {
            do {
                try CloudRedirectRuntime.install()
                exit(EXIT_SUCCESS)
            } catch {
                FileHandle.standardError.write(Data((error.localizedDescription + "\n").utf8))
                exit(EXIT_FAILURE)
            }
        }
        if args.contains("--onlinefix-sync") {
            exit(OnlineFixSync.run())
        }
        return false
    }

    public static func view(for page: MacSteamPage) -> AnyView {
        _ = pages
        switch page {
        case .store:
            return AnyView(StorePage(model: pages.storeModel))
        case .fixes:
            return AnyView(FixesPage(model: pages.fixesModel))
        case .importApps:
            return AnyView(ImportPage(model: pages.importModel))
        case .apps:
            return AnyView(GamesPage(model: pages.gamesModel, apps: pages.appsModel,
                                     imports: pages.importModel, fixes: pages.fixesModel))
        case .myGames:
            return OnlineFixEmbed.view(for: .myGames)
        case .addGames:
            return OnlineFixEmbed.view(for: .addGames)
        case .install:
            return AnyView(InstallPage(model: pages.installModel))
        case .repair:
            return AnyView(RepairPage(model: pages.repairModel))
        case .settings:
            return AnyView(SettingsPage(model: pages.settingsModel))
        case .cloudSaves:
            return AnyView(CloudSavesPage(model: pages.cloudSavesModel))
        }
    }
}

public enum MacSteamPageView {
    case games
}

@MainActor
public struct MacSteamPanel: View {
    let page: MacSteamPage
    public init(page: MacSteamPage) { self.page = page }

    public var body: some View {
        MacSteamIntegration.view(for: page)
    }
}

@MainActor
public struct MacSteamAchievementsPanel: View {
    @State private var appID = ""
    @State private var message = "The installed dylib discovers schemas through Steam reviews and fills Steam's achievement cache. Restart Steam after installing this update."
    public init() {}

    public var body: some View {
        Form {
            Section("Achievement cache") {
                TextField("Steam App ID", text: $appID)
                Button("Refresh Cached Achievement List") {
                    guard let id = Int(appID), id > 0 else { message = "Enter a positive Steam App ID."; return }
                    let synced = AchievCache.syncNow(appID: id)
                    message = synced ? "Achievement list refreshed from the cached schema." : "No schema is cached yet. Open the game's library page in Steam, then try again."
                }
                Text(message).textSelection(.enabled)
            }
            Section("How it works") {
                Text("Uses the Definitive fork's schema-owner discovery, per-account cache writer, stats response sanitization and library UI fixes. Cached progress remains separate from schema discovery.")
            }
        }.formStyle(.grouped)
    }
}
