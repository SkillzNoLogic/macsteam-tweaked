import SwiftUI

// MARK: - Status

struct StatusView: View {
    @State private var overallTitle = ""
    @State private var overallDetail = ""
    @State private var steamLocation = ""
    @State private var notProtonVersion = ""
    @State private var blockSteamUpdates = false
    @State private var crossOverInstalls: [CrossOverInstall] = []
    @State private var componentsStatus = ""

    var body: some View {
        PageScroll(maxWidth: 760) {
            // Overall status banner
            HStack(spacing: 16) {
                GlassIcon(symbol: overallTitle.isEmpty ? "circle.dashed" : "checkmark", size: 48, tint: overallTitle.isEmpty ? nil : .green)
                VStack(alignment: .leading, spacing: 3) {
                    Text(overallTitle.isEmpty ? "Status" : overallTitle)
                        .font(.title3.weight(.semibold))
                    ValueText(value: overallDetail)
                        .font(.callout)
                }
                Spacer()
            }
            .padding(18)
            .glassEffect(.regular, in: .rect(cornerRadius: 30))

            GlassSection(title: "Steam") {
                GlassRow(title: "Location", subtitle: steamLocation.isEmpty ? "—" : steamLocation) {
                    Button("Choose…") {}
                        .buttonStyle(.glass)
                }
                RowDivider()
                GlassRow(
                    title: "NotProton",
                    subtitle: notProtonVersion.isEmpty ? "—" : "Installed (\(notProtonVersion))",
                    status: notProtonVersion.isEmpty ? .inactive : .ok
                )
                RowDivider()
                GlassRow(title: "Block Steam client updates", subtitle: "The Steam client will not update itself.") {
                    Toggle("", isOn: $blockSteamUpdates)
                        .labelsHidden()
                        .toggleStyle(.switch)
                }
                RowDivider()
                GlassRow(title: "Controller permission", subtitle: "Clear Steam's controller permission so macOS asks for it again.") {
                    Button("Reset") {}
                        .buttonStyle(.glass)
                }
            }

            VStack(alignment: .trailing, spacing: 12) {
                GlassSection(title: "CrossOver") {
                    if crossOverInstalls.isEmpty {
                        GlassRow(title: "No CrossOver found", subtitle: "Add a CrossOver install to run Windows games.", status: .inactive)
                    } else {
                        ForEach(Array(crossOverInstalls.enumerated()), id: \.element.id) { index, install in
                            if index > 0 { RowDivider() }
                            CrossOverRow(install: install)
                        }
                    }
                }
                Button("Add CrossOver…", systemImage: "plus") {}
                    .buttonStyle(.glass)
            }

            GlassSection(title: "NotProton Components") {
                GlassRow(
                    title: "Components",
                    subtitle: componentsStatus.isEmpty ? "—" : componentsStatus,
                    status: componentsStatus.isEmpty ? .inactive : .ok
                )
            }

            GlassSection(title: "Maintenance") {
                GlassRow(title: "Repair Steam", subtitle: "Restore Steam to its original state.") {
                    Button("Repair") {}
                        .buttonStyle(.glass)
                }
                RowDivider()
                GlassRow(title: "Remove Everything", subtitle: "Remove NotProton and restore Steam to its original state.") {
                    Button("Remove", role: .destructive) {}
                        .buttonStyle(.glass)
                        .tint(.red)
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Refresh", systemImage: "arrow.clockwise") {}
            }
        }
    }
}

struct CrossOverRow: View {
    let install: CrossOverInstall

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            StatusDot(kind: .ok).padding(.top, 6)
            VStack(alignment: .leading, spacing: 2) {
                Text(install.name).font(.body.weight(.medium))
                Group {
                    Text("Build \(install.build)")
                    Text(install.version)
                    Text(install.path).textSelection(.enabled)
                }
                .font(.callout)
                .foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("Runner \(install.runnerSize)")
                Text("Templates \(install.templatesSize)")
            }
            .font(.callout)
            .foregroundStyle(.secondary)
            .monospacedDigit()
            Menu {
                Button("Reveal in Finder") {}
                Divider()
                Button("Remove…", role: .destructive) {}
            } label: {
                Image(systemName: "ellipsis")
            }
            .menuIndicator(.hidden)
            .buttonStyle(.glass)
            .buttonBorderShape(.circle)
            .fixedSize()
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
    }
}

// MARK: - Prefixes

struct PrefixesView: View {
    @State private var prefixes: [WinePrefix] = []
    @State private var selection = Set<WinePrefix.ID>()
    @State private var sortOrder = [KeyPathComparator(\WinePrefix.game)]

    var body: some View {
        GlassTablePanel(isEmpty: prefixes.isEmpty, emptySymbol: "externaldrive", emptyTitle: "No Prefixes") {
            Table(prefixes, selection: $selection, sortOrder: $sortOrder) {
                TableColumn("Game", value: \.game)
                TableColumn("Tool", value: \.tool)
                TableColumn("App ID", value: \.appID) { Text(String($0.appID)).monospacedDigit() }
                    .width(min: 70, ideal: 90)
                TableColumn("Library", value: \.library)
                    .width(min: 70, ideal: 90)
                TableColumn("Private Size", value: \.privateSize) { Text($0.privateSize).monospacedDigit() }
                    .width(min: 80, ideal: 100)
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Menu("Tools", systemImage: "wrench.adjustable") {
                    // Add your per-prefix tools here.
                    Button("Back Up Prefix") {}
                }
                .disabled(selection.isEmpty)
                Button("Reveal in Finder", systemImage: "folder") {}
                    .disabled(selection.isEmpty)
            }
            ToolbarSpacer(.fixed, placement: .primaryAction)
            ToolbarItem(placement: .primaryAction) {
                Button("Refresh", systemImage: "arrow.clockwise") {}
            }
        }
    }
}

// MARK: - Prefix Backups

struct PrefixBackupsView: View {
    @State private var backups: [PrefixBackup] = []
    @State private var selection = Set<PrefixBackup.ID>()

    var body: some View {
        GlassTablePanel(isEmpty: backups.isEmpty, emptySymbol: "externaldrive.badge.timemachine", emptyTitle: "No Backups") {
            Table(backups, selection: $selection) {
                TableColumn("Backup", value: \.name)
                TableColumn("Game", value: \.game)
                TableColumn("Created") { Text($0.created, format: .dateTime.day().month().year().hour().minute()) }
                TableColumn("Size", value: \.size)
                    .width(min: 70, ideal: 90)
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button("Reveal in Finder", systemImage: "folder") {}
                    .disabled(selection.isEmpty)
                Button("Delete", systemImage: "trash") {}
                    .disabled(selection.isEmpty)
                Button("Delete All", systemImage: "trash.slash") {}
                    .disabled(backups.isEmpty)
            }
            ToolbarSpacer(.fixed, placement: .primaryAction)
            ToolbarItem(placement: .primaryAction) {
                Button("Refresh", systemImage: "arrow.clockwise") {}
            }
        }
    }
}

/// Wraps a table in a glass panel, with an empty state when there are no rows.
struct GlassTablePanel<TableContent: View>: View {
    let isEmpty: Bool
    let emptySymbol: String
    let emptyTitle: String
    @ViewBuilder var table: TableContent

    var body: some View {
        Group {
            if isEmpty {
                GlassEmptyState(symbol: emptySymbol, title: emptyTitle)
            } else {
                table
                    .tableStyle(.inset)
                    .scrollContentBackground(.hidden)
                    .padding(6)
                    .glassEffect(.regular, in: .rect(cornerRadius: 28))
                    .padding(24)
            }
        }
    }
}
