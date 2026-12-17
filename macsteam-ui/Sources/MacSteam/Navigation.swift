import AppKit
import SwiftUI
import MacSteamCore
import NotProtonCore
import MacGameFixCore

enum Page: String, CaseIterable, Identifiable, Hashable {
    case store, fixes, importApps, apps
    case myGames, addGames
    case install, repairSteam, settings, cloudSaves
    case status, prefixes, prefixBackups, plugins, crossOverInstall, bridgeplay, updates, achievements
    case gameFixes, improvements, recomp, controllers, gameReport, gameFixSettings

    var id: Self { self }

    var title: String {
        switch self {
        case .store: "Store"
        case .fixes: "Fixes"
        case .importApps: "Import Apps"
        case .apps: "Apps"
        case .myGames: "My Games"
        case .addGames: "Add Games"
        case .install: "Install"
        case .repairSteam: "Repair Steam"
        case .settings: "Settings"
        case .cloudSaves: "Cloud Saves"
        case .status: "Status"
        case .prefixes: "Prefixes"
        case .prefixBackups: "Prefix Backups"

        case .plugins: "Plugins"
        case .crossOverInstall: "Install CrossOver"
        case .bridgeplay: "Bridgeplay"
        case .updates: "Updates"
        case .achievements: "Achievements"
        case .gameFixes: "Games"
        case .improvements: "Improvements"
        case .recomp: "Recomp"
        case .controllers: "Game Feel"
        case .gameReport: "Game Report"
        case .gameFixSettings: "Settings"
        }
    }

    var tint: Color {
        switch self {
        case .store: .blue
        case .fixes: .red
        case .importApps: .green
        case .apps: .indigo
        case .myGames: .orange
        case .addGames: .yellow
        case .install: .blue
        case .repairSteam: .gray
        case .settings: .gray
        case .cloudSaves: .cyan
        case .status: .green
        case .prefixes: .purple
        case .prefixBackups: .pink

        case .plugins: .purple
        case .crossOverInstall: .orange
        case .bridgeplay: .teal
        case .updates: .blue
        case .achievements: .yellow
        case .gameFixes: .red
        case .improvements: .orange
        case .recomp: .green
        case .controllers: .purple
        case .gameReport: .cyan
        case .gameFixSettings: .gray
        }
    }

    var symbol: String {
        switch self {
        case .store: "cart"
        case .fixes: "cross.case"
        case .importApps: "square.and.arrow.down"
        case .apps: "square.grid.2x2"
        case .myGames: "gamecontroller"
        case .addGames: "plus.square.on.square"
        case .install: "shield.lefthalf.filled"
        case .repairSteam: "wrench.and.screwdriver"
        case .settings: "gearshape"
        case .cloudSaves: "icloud"
        case .status: "checklist"
        case .prefixes: "externaldrive"
        case .prefixBackups: "externaldrive.badge.timemachine"

        case .plugins: "puzzlepiece.extension"
        case .crossOverInstall: "shippingbox"
        case .bridgeplay: "gift"
        case .updates: "arrow.down.circle"
        case .achievements: "trophy"
        case .gameFixes: "bandage"
        case .improvements: "slider.horizontal.3"
        case .recomp: "hammer"
        case .controllers: "gamecontroller"
        case .gameReport: "doc.text.magnifyingglass"
        case .gameFixSettings: "gearshape"
        }
    }
}

enum SidebarSection: String, CaseIterable, Identifiable {
    case library = "Library"
    case onlineFix = "OnlineFix"
    case macSteam = "macSteam"
    case notProton = "NotProton"
    case macGameFix = "MacGameFix"

    var id: Self { self }

    var pages: [Page] {
        switch self {
        case .library: [.importApps, .apps]
        case .onlineFix: []
        case .macSteam: [.install, .repairSteam, .settings, .achievements, .updates]
        case .notProton: [.crossOverInstall, .bridgeplay, .status, .prefixes, .prefixBackups, .plugins]
        case .macGameFix: [.gameFixes, .improvements, .recomp, .controllers, .gameReport, .gameFixSettings]
        }
    }
}

enum AppAppearance: String, CaseIterable, Identifiable {
    case light, dark

    var id: Self { self }
    var title: String { rawValue.capitalized }
    var symbol: String { self == .light ? "sun.max.fill" : "moon.fill" }
    var colorScheme: ColorScheme { self == .light ? .light : .dark }
}

struct RootView: View {
    @State private var selection: Page? = CommandLine.arguments.contains("--review") ? .gameFixes : .install
    @AppStorage("appearance") private var appearance: AppAppearance = .dark

    var body: some View {
        // Visibility is pinned to .all so the sidebar can never be collapsed.
        NavigationSplitView(columnVisibility: .constant(.all)) {
            Sidebar(selection: $selection)
            .navigationSplitViewColumnWidth(min: 210, ideal: 236, max: 290)
            .toolbar(removing: .sidebarToggle)
            .background { FrostedBackground() }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                AppearanceToggle(appearance: $appearance)
                    .padding(.horizontal, 12)
                    .padding(.bottom, 10)
                    .padding(.top, 8)
                    .background(.regularMaterial)
            }
        } detail: {
            let page = selection ?? .store
            ZStack {
                // A minimum of 0: a page taller than the window must not push the split view,
                // sidebar included, out of it.
                PageRouter(page: page)
                    .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
                    .id(page)
                    .transition(.opacity)
            }
            .animation(.easeOut(duration: 0.15), value: page)
            .navigationTitle(page.title)
            .background { FrostedBackground() }
            .toolbarBackgroundVisibility(.hidden, for: .windowToolbar)
        }
        .preferredColorScheme(appearance.colorScheme)
        .onAppear {
            UISmokeTest.select = { selection = $0 }
            MacGameFixIntegration.start { page in
                selection = switch page {
                case .games: .gameFixes
                case .improvements: .improvements
                case .recomp: .recomp
                case .controllers: .controllers
                case .report: .gameReport
                case .settings: .gameFixSettings
                }
            }
        }
    }
}

/// Light / dark switch pinned to the bottom of the sidebar.
struct AppearanceToggle: View {
    @Binding var appearance: AppAppearance

    private let options = AppAppearance.allCases
    private var selectedIndex: Int { options.firstIndex(of: appearance) ?? 0 }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options) { option in
                let isSelected = appearance == option
                Button {
                    select(option)
                } label: {
                    Label(option.title, systemImage: option.symbol)
                        .font(.callout.weight(.medium))
                        .symbolEffect(.bounce, value: isSelected)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                        .contentShape(.capsule)
                }
                .buttonStyle(.plain)
                .foregroundStyle(isSelected ? .primary : .secondary)
            }
        }
        // Sliding selection pill.
        .background(alignment: .leading) {
            GeometryReader { proxy in
                let segment = proxy.size.width / CGFloat(options.count)
                Capsule()
                    .fill(.primary.opacity(0.12))
                    .frame(width: segment)
                    .offset(x: segment * CGFloat(selectedIndex))
            }
        }
        .animation(.spring(duration: 0.4, bounce: 0.25), value: appearance)
        .padding(4)
        .glassEffect(.regular.interactive(), in: .capsule)
    }

    private func select(_ option: AppAppearance) {
        guard option != appearance else { return }
        AppearanceTransition.crossfade(to: option)
        appearance = option
    }
}

/// Cross-fades the whole window (title bar included) between light and dark.
enum AppearanceTransition {
    static func crossfade(to option: AppAppearance, duration: CFTimeInterval = 0.45) {
        guard let window = NSApp.keyWindow ?? NSApp.mainWindow else { return }
        // The theme frame is the content view's superview; fading it covers the toolbar too.
        if let layer = (window.contentView?.superview ?? window.contentView)?.layer {
            let fade = CATransition()
            fade.type = .fade
            fade.duration = duration
            fade.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            layer.add(fade, forKey: "appearanceCrossfade")
        }
        // Switch the window now, in the same transaction as the fade, rather than
        // waiting for SwiftUI's preferredColorScheme to catch up on the next pass.
        window.appearance = NSAppearance(named: option == .dark ? .darkAqua : .aqua)
    }
}

private struct PageRouter: View {
    let page: Page

    var body: some View {
        switch page {
        case .store: MacSteamPanel(page: .store)
        case .fixes: MacSteamPanel(page: .fixes)
        case .importApps: MacSteamPanel(page: .importApps)
        case .apps: MacSteamPanel(page: .apps)
        case .myGames: MacSteamPanel(page: .myGames)
        case .addGames: MacSteamPanel(page: .addGames)
        case .install: MacSteamPanel(page: .install)
        case .repairSteam: MacSteamPanel(page: .repair)
        case .settings: MacSteamPanel(page: .settings)
        case .cloudSaves: MacSteamPanel(page: .cloudSaves)
        case .status: NotProtonPanel(page: .status)
        case .prefixes: NotProtonPanel(page: .prefixes)
        case .prefixBackups: NotProtonPanel(page: .backups)
        case .plugins: NotProtonPanel(page: .plugins)
        case .crossOverInstall: CrossOverInstallView()
        case .bridgeplay: BridgeplayView()
        case .updates: UpdateSettingsView()
        case .achievements: MacSteamAchievementsPanel()
        case .gameFixes: MacGameFixPanel(page: .games)
        case .improvements: MacGameFixPanel(page: .improvements)
        case .recomp: MacGameFixPanel(page: .recomp)
        case .controllers: MacGameFixPanel(page: .controllers)
        case .gameReport: MacGameFixPanel(page: .report)
        case .gameFixSettings: MacGameFixPanel(page: .settings)
        }
    }
}
