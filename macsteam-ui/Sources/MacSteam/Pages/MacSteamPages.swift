import SwiftUI

// MARK: - Install

enum InstallState {
    case unknown, installed, notInstalled

    var title: String {
        switch self {
        case .unknown: "Not Checked"
        case .installed: "Installed"
        case .notInstalled: "Not Installed"
        }
    }

    var symbol: String {
        switch self {
        case .unknown: "questionmark"
        case .installed: "checkmark"
        case .notInstalled: "xmark"
        }
    }

    var tint: Color? {
        switch self {
        case .unknown: nil
        case .installed: .green
        case .notInstalled: .orange
        }
    }
}

struct InstallView: View {
    @State private var state: InstallState = .unknown
    @State private var detail = ""

    var body: some View {
        HeroPage(
            symbol: state.symbol,
            tint: state.tint,
            title: state.title,
            subtitle: detail
        ) {
            Button("Open Steam") {}
                .buttonStyle(.glass)
            Button("Allow Updates") {}
                .buttonStyle(.glass)
            Button("Uninstall", role: .destructive) {}
                .buttonStyle(.glass)
            Button(state == .installed ? "Reinstall" : "Install") {}
                .buttonStyle(.glassProminent)
        }
    }
}

// MARK: - Repair Steam

struct RepairSteamView: View {
    @State private var steamBuild = ""

    var body: some View {
        HeroPage(
            symbol: "wrench.and.screwdriver",
            tint: nil,
            title: "Repair Steam",
            subtitle: "Current Steam Build: \(steamBuild.isEmpty ? "—" : steamBuild)"
        ) {
            Button("Open Steam") {}
                .buttonStyle(.glass)
            Button("Repair") {}
                .buttonStyle(.glassProminent)
        }
    }
}

/// Centered status hero with a floating action bar.
struct HeroPage<Actions: View>: View {
    let symbol: String
    let tint: Color?
    let title: String
    var subtitle: String = ""
    @ViewBuilder var actions: Actions

    var body: some View {
        VStack(spacing: 18) {
            GlassIcon(symbol: symbol, size: 112, tint: tint)
            VStack(spacing: 6) {
                Text(title)
                    .font(.system(size: 30, weight: .semibold, design: .rounded))
                    .contentTransition(.interpolate)
                if !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                        .textSelection(.enabled)
                        .contentTransition(.numericText())
                }
            }
        }
        .animation(.smooth(duration: 0.4), value: title)
        .animation(.smooth(duration: 0.4), value: subtitle)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            GlassActionBar { actions }
        }
    }
}

// MARK: - Settings

struct SettingsView: View {
    @State private var luaSource: LuaSource = .luaTools
    @State private var signedInAs = ""
    @State private var hideWhatsNew = false
    @State private var hideCloudErrors = false
    @State private var autoCheckUpdates = false

    var body: some View {
        PageScroll(maxWidth: 680) {
            PageHeader(title: "Settings")

            GlassSection(title: "Lua Source") {
                GlassRow(
                    title: "Lua source",
                    subtitle: "Where the Steam store button gets Lua and manifests. Applies immediately. Hubcap uses the API key from the Hubcap tab."
                ) {
                    Picker("Lua source", selection: $luaSource) {
                        ForEach(LuaSource.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .labelsHidden()
                    .pickerStyle(.menu)
                    .fixedSize()
                }
                RowDivider()
                GlassRow(title: "LuaTools / Discord", subtitle: "Required when LuaTools is the Lua source.") {
                    HStack(spacing: 10) {
                        if signedInAs.isEmpty {
                            Button("Sign In") {}
                                .buttonStyle(.glassProminent)
                        } else {
                            Text(signedInAs)
                                .font(.callout)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .truncationMode(.middle)
                                .frame(maxWidth: 160, alignment: .trailing)
                            Button("Sign Out") {}
                                .buttonStyle(.glass)
                        }
                    }
                    .animation(.snappy, value: signedInAs)
                }
            }

            GlassSection(title: "General") {
                GlassRow(title: "Hide What's New shelf") {
                    Toggle("", isOn: $hideWhatsNew).labelsHidden()
                }
                RowDivider()
                GlassRow(
                    title: "Hide Steam Cloud errors",
                    subtitle: "Hide error indicators and notifications; skip launch warnings. Cloud sync stays on. Restart Steam to apply."
                ) {
                    Toggle("", isOn: $hideCloudErrors).labelsHidden()
                }
            }

            GlassSection(title: "Updates") {
                GlassRow(title: "Automatically check for updates") {
                    Toggle("", isOn: $autoCheckUpdates).labelsHidden()
                }
                RowDivider()
                GlassRow(title: "Check for updates", subtitle: nil) {
                    Button("Check Now") {}
                        .buttonStyle(.glass)
                }
            }
        }
        .toggleStyle(.switch)
    }
}

// MARK: - Cloud Saves

struct CloudSavesView: View {
    @State private var runtimeStatus = ""
    @State private var provider: CloudProvider = .localStorage

    var body: some View {
        PageScroll(maxWidth: 720) {
            PageHeader(
                title: "Cloud Saves",
                subtitle: "CloudRedirect makes Steam Cloud work for games macSteam unlocks: the client sees normal cloud saves, and the bytes live in the account or folder you choose."
            )

            GlassSection(title: "Runtime") {
                GlassRow(
                    title: "CloudRedirect runtime",
                    subtitle: "The dylib and credential helper Steam loads. Installs beside macSteam's own dylib."
                ) {
                    Button("Update") {}
                        .buttonStyle(.glass)
                }
                RowDivider()
                GlassRow(title: "Status", status: runtimeStatus.isEmpty ? .inactive : .ok) {
                    ValueText(value: runtimeStatus)
                }
                RowDivider()
                GlassRow(title: "Remove from Steam") {
                    Button("Remove", role: .destructive) {}
                        .buttonStyle(.glass)
                }
            }

            GlassSection(title: "Cloud Provider", footer: provider.summary) {
                GlassRow(title: "Cloud service") {
                    Picker("Cloud service", selection: $provider) {
                        ForEach(CloudProvider.allCases.filter(\.isLocal)) { Text($0.rawValue).tag($0) }
                        Divider()
                        ForEach(CloudProvider.allCases.filter { !$0.isLocal }) { Text($0.rawValue).tag($0) }
                    }
                    .labelsHidden()
                    .pickerStyle(.menu)
                    .fixedSize()
                }
                RowDivider()
                GlassRow(
                    title: "Provider setup",
                    subtitle: "Sign in or enter credentials in CloudRedirect's own window. Games, backups and migration live there too."
                ) {
                    Button(provider.setupTitle) {}
                        .contentTransition(.interpolate)
                        .buttonStyle(.glassProminent)
                }
            }

            GlassSection(
                title: "Configuration",
                footer: "Install requires Steam to be quit for the removal step; macSteam re-signs Steam afterwards. Sign-ins are kept in your login keychain by the credential helper."
            ) {
                GlassRow(title: "Configuration folder", subtitle: "Provider settings and cloud data are kept in this folder.") {
                    Button("Show in Finder", systemImage: "folder") {}
                        .buttonStyle(.glass)
                }
            }
        }
        .animation(.snappy, value: provider)
    }
}
