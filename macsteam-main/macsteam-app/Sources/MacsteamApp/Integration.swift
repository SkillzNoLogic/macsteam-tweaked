import AppKit
import SwiftUI
public enum MacSteamPage { case install, repair, importApps, apps, settings }
@MainActor
public struct MacSteamPanel: NSViewControllerRepresentable {
    let page: MacSteamPage
    public init(page: MacSteamPage) { self.page = page }
    public func makeNSViewController(context: Context) -> NSViewController {
        let store = ConfigStore()
        store.load()
        switch page {
        case .install: return InstallViewController()
        case .repair: return RepairViewController()
        case .importApps: return ImportViewController(store: store, onConfigChanged: {})
        case .apps, .settings:
            let controller = ConfigViewController(store: store)
            controller.select(section: page == .apps ? .apps : .settings)
            return controller
        }
    }
    public func updateNSViewController(_ controller: NSViewController, context: Context) {}
}

@MainActor
public struct MacSteamAchievementsPanel: View {
    @State private var appID = ""
    @State private var message = "The installed dylib discovers schemas through Steam reviews and fills Steam’s achievement cache. Restart Steam after installing this update."
    public init() {}
    public var body: some View {
        Form {
            Section("Achievement cache") {
                TextField("Steam App ID", text: $appID)
                Button("Refresh Cached Achievement List") {
                    guard let id = Int(appID), id > 0 else { message = "Enter a positive Steam App ID."; return }
                    let synced = AchievCache.syncNow(appID: id)
                    message = synced ? "Achievement list refreshed from the cached schema." : "No schema is cached yet. Open the game’s library page in Steam, then try again."
                }
                Text(message).textSelection(.enabled)
            }
            Section("How it works") {
                Text("Uses the Definitive fork’s schema-owner discovery, per-account cache writer, stats response sanitization and library UI fixes. Cached progress remains separate from schema discovery.")
            }
        }.formStyle(.grouped)
    }
}
