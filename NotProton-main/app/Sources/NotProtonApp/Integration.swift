import SwiftUI
import AppKit
public enum NotProtonPage: String { case status, prefixes, backups, plugins }
@MainActor
public struct NotProtonPanel: View {
    let page: NotProtonPage
    // Shared, so a running install or rebuild survives leaving its page.
    private let status = NotProtonIntegration.status
    private let prefixes = NotProtonIntegration.prefixes
    private let plugins = NotProtonIntegration.plugins
    public init(page: NotProtonPage) { self.page = page }
    public var body: some View {
        Group {
            switch page {
            case .status: StatusView()
            case .prefixes: PrefixesView()
            case .backups: BackupsView()
            case .plugins: PluginsView()
            }
        }
        .environment(status).environment(prefixes).environment(plugins)
        .task { if page == .status, status.snapshot != nil, status.isIdle { await status.refresh() } }
        .onDisappear { if page != .status { prefixes.forgetOutcome() } }
        .onChange(of: status.snapshot?.installedRunners.map(\.id)) {
            if prefixes.hasLoaded { Task { await prefixes.load() } }
        }
    }
}
public enum NotProtonIntegration {
    public static let version = AppVersion.bundled

    @MainActor static let status = SystemStatus()
    @MainActor static let prefixes = PrefixesModel()
    @MainActor static let plugins = PluginsModel()

    public static func validateResources() throws {
        _ = try InstallPayload.locate()
        _ = try BridgePayload.locate()
    }
    @MainActor public static func start() {
        AppLog.start()
        if let executable = Bundle.main.executableURL {
            RebuildPrefixCommand.refreshExecutableRecord(executable, in: SupportPaths.support)
        }
    }
    @MainActor public static func handleCommand() -> Bool {
        let args = CommandLine.arguments.dropFirst()
        guard args.first == RebuildPrefixCommand.flag || args.contains(RemoveEverythingCommand.flag) else { return false }
        Launch.main()
        return true
    }
}
