import SwiftUI
import AppKit
public enum MacGameFixPage { case games, improvements, recomp, controllers, report, settings }
@MainActor
public struct MacGameFixPanel: View {
    let page: MacGameFixPage
    @StateObject private var model = Model.shared
    public init(page: MacGameFixPage) { self.page = page }
    public var body: some View {
        Group {
            switch model.tab {
            case .crossOver: CrossOverView(model: model)
            case .games: GamesView(model: model)
            case .improvements: EngineView(model: model)
            case .recomp: NativeBuildsView(model: model)
            case .gameFeel: ControllersView(model: model)
            case .report: ReportView(model: model)
            case .settings: SettingsView(model: model)
            }
        }
        .padding(16).font(.appBody)
        .onAppear {
            switch page {
            case .games: model.tab = .games
            case .improvements: model.tab = .improvements
            case .recomp: model.tab = .recomp
            case .controllers: model.tab = .gameFeel
            case .report: model.tab = .report
            case .settings: model.tab = .settings
            }
            WindowApp.closedWhileBusy = false; model.scan(); model.refreshPlugins()
        }
        .sheet(item: $model.whatHappened) { WhatHappenedSheet(what: $0, catalog: model.catalogVersion) }
        .sheet(item: $model.beforePlay) { BeforePlaySheet(what: $0) }
    }
}
public enum MacGameFixIntegration {
    public static func handleCommand() -> Bool {
        guard CommandLine.arguments.dropFirst().contains(where: { $0.hasPrefix("--") && $0 != "--review" }) else { return false }
        Entry.main()
        return true
    }
    @MainActor public static func shouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        WindowApp().applicationShouldTerminate(sender)
    }
}
