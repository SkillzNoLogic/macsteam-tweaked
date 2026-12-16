import SwiftUI
import AppKit
public enum NotProtonPage: String { case status, prefixes, backups, plugins }
@MainActor
public struct NotProtonPanel: View {
    let page: NotProtonPage
    @State private var status = SystemStatus()
    @State private var prefixes = PrefixesModel()
    @State private var plugins = PluginsModel(config: SupportPaths.configPlugins)
    public init(page: NotProtonPage) { self.page = page }
    public var body: some View {
        Group {
            switch page {
            case .status: StatusView()
            case .prefixes: PrefixesView()
            case .backups: BackupsView()
            case .plugins: PluginsView()
            }
        }.environment(status).environment(prefixes).environment(plugins)
    }
}
public enum NotProtonIntegration {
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
    public static func handleCommand() -> Bool {
        let args = CommandLine.arguments.dropFirst()
        guard args.first == RebuildPrefixCommand.flag || args.contains(RemoveEverythingCommand.flag) else { return false }
        Launch.main()
        return true
    }
}
