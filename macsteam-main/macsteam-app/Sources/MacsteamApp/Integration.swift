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
