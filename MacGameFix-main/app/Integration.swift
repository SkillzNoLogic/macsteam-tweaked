import SwiftUI
import AppKit
public enum MacGameFixPage {
    case games, improvements, recomp, controllers, report, settings

    init(_ tab: AppTab) {
        switch tab {
        case .games, .crossOver: self = .games
        case .improvements: self = .improvements
        case .recomp: self = .recomp
        case .gameFeel: self = .controllers
        case .report: self = .report
        case .settings: self = .settings
        }
    }
}

/// One MacGameFix tab as a page, with what ContentView puts around its tabs: the notices and the status line.
@MainActor
public struct MacGameFixPanel: View {
    let page: MacGameFixPage
    @ObservedObject private var model = Model.shared
    @State private var size = CGSize.zero
    @State private var crossOverGames = false
    public init(page: MacGameFixPage) { self.page = page }

    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if model.hasBanner { UpdateBanner(model: model) }
            if !model.behind.isEmpty { FixesBanner(model: model) }
            if model.pluginsNotice { PluginsBanner(model: model) }
            if model.fansOffer { FansBanner(model: model) }
            content.scrollContentBackground(.hidden).frame(maxWidth: .infinity, maxHeight: .infinity)
            if model.busy || !model.status.isEmpty {
                HStack {
                    if model.busy {
                        if let progress = model.progress {
                            ProgressView(value: progress).frame(width: 160)
                        } else {
                            ProgressView().controlSize(.small)
                        }
                    }
                    Text(model.status).font(.appCallout).lineLimit(2)
                }
            }
        }
        .padding(16).font(.appBody)
        .onGeometryChange(for: CGSize.self, of: { $0.size }) { size = $0 }
        .environment(\.windowSize, size)
        .onAppear { MacGameFixIntegration.scanOnce() }
        .sheet(item: $model.whatHappened) { WhatHappenedSheet(what: $0, catalog: model.catalogVersion) }
        .sheet(item: $model.beforePlay) { BeforePlaySheet(what: $0) }
    }

    @ViewBuilder private var content: some View {
        switch page {
        case .games:
            VStack(spacing: 8) {
                // The CrossOver tab, where Settings asks for it.
                if model.crossOverOn {
                    Picker("Show", selection: $crossOverGames) {
                        Text("NotProton").tag(false)
                        Text("CrossOver").tag(true)
                    }
                    .pickerStyle(.segmented).labelsHidden().fixedSize()
                }
                if model.crossOverOn && crossOverGames { CrossOverView(model: model) } else { GamesView(model: model) }
            }
        case .improvements: EngineView(model: model)
        case .recomp: NativeBuildsView(model: model)
        case .controllers: ControllersView(model: model)
        case .report: ReportView(model: model)
        case .settings: SettingsView(model: model)
        }
    }
}

public enum MacGameFixIntegration {
    public static let version = Catalog.appVersion

    @MainActor private static var scanned = false

    /// Makes the model before any view asks for it.
    @MainActor public static func prepare() { _ = Model.shared }

    /// `open` brings one of the pages forward, for a button that leads to another.
    @MainActor public static func start(open: @escaping (MacGameFixPage) -> Void) {
        Model.shared.onOpenTab = { open(MacGameFixPage($0)) }
    }

    /// Each look runs every game's installer: once for the app, as the standalone window does, not on every page.
    @MainActor static func scanOnce() {
        guard !scanned else { return }
        scanned = true
        Model.shared.scan()
        Model.shared.refreshPlugins()
    }

    public static func handleCommand() -> Bool {
        guard CommandLine.arguments.dropFirst().contains(where: { $0.hasPrefix("--") && $0 != "--review" }) else { return false }
        Entry.main()
        return true
    }
    @MainActor public static func shouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        WindowApp().applicationShouldTerminate(sender)
    }
}
