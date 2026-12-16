import SwiftUI

// MARK: - Store

struct StoreView: View {
    @State private var source: LuaSource = .luaTools

    var body: some View {
        Group {
            switch source {
            case .luaTools: LuaToolsStoreView().transition(.blurReplace)
            case .hubcap: HubcapStoreView().transition(.blurReplace)
            }
        }
        .animation(.smooth(duration: 0.35), value: source)
        .padding(.horizontal, 32)
        .padding(.top, 28)
        .frame(maxWidth: 820)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Picker("Source", selection: $source) {
                    ForEach(LuaSource.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .fixedSize()
            }
        }
    }
}

private struct LuaToolsStoreView: View {
    @State private var query = ""
    @State private var results: [SteamGame] = []
    @State private var remainingToday: Int? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            PageHeader(title: "Store", subtitle: "Search Steam to add a game") {
                CountPill(symbol: "gauge.with.dots.needle.33percent", text: "\(remainingToday.map(String.init) ?? "—") left today")
            }

            GlassSearchField(prompt: "Search Steam by game name or App ID", text: $query, large: true) {}

            if results.isEmpty {
                GlassEmptyState(
                    symbol: "magnifyingglass",
                    title: "Find a game",
                    message: "Search Steam for a game, or enter its App ID."
                )
            } else {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(results) { game in
                            GameResultRow(game: game) {
                                Button("Add") {}
                                    .buttonStyle(.glassProminent)
                            }
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
        }
    }
}

private struct HubcapStoreView: View {
    @State private var query = ""
    @State private var isConnected = false
    @State private var games: [SteamGame] = []
    @State private var installedCount: Int? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack(alignment: .top, spacing: 16) {
                GlassIcon(symbol: "shippingbox.fill", size: 56, tint: .blue)
                PageHeader(
                    title: "Find games in Hubcap",
                    subtitle: "Browse 100 games at a time and install Lua manifests directly into macSteam."
                ) {
                    CountPill(symbol: "checkmark.circle", text: "\(installedCount.map(String.init) ?? "—") installed")
                }
            }

            GlassSection(title: "Connection") {
                GlassRow(
                    title: isConnected ? "Connected" : "Not connected",
                    subtitle: isConnected ? nil : "Add an access key in Settings.",
                    status: isConnected ? .ok : .inactive
                ) {
                    Button("Settings", systemImage: "gearshape") {}
                        .buttonStyle(.glass)
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("Library")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(.leading, 6)
                HStack(spacing: 10) {
                    GlassSearchField(prompt: "Search Hubcap by title or App ID", text: $query) {}
                    Button("Reload", systemImage: "arrow.clockwise") {}
                        .labelStyle(.iconOnly)
                        .buttonStyle(.glass)
                        .buttonBorderShape(.circle)
                        .controlSize(.large)
                }
            }

            Group {
                if games.isEmpty {
                    GlassEmptyState(
                        symbol: "books.vertical",
                        title: "Browse the Hubcap library",
                        message: "Load a page to start browsing."
                    )
                } else {
                    ScrollView {
                        LazyVStack(spacing: 10) {
                            ForEach(games) { game in
                                GameResultRow(game: game) {
                                    Button("Install") {}
                                        .buttonStyle(.glassProminent)
                                }
                            }
                        }
                        .padding(12)
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 200, maxHeight: .infinity)
            .glassEffect(.regular, in: .rect(cornerRadius: 34))

            HStack(spacing: 10) {
                if !isConnected {
                    Text("Open Hubcap Settings to add your access key.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                    Button("Paste Access Key", systemImage: "doc.on.clipboard") {}
                        .labelStyle(.iconOnly)
                        .buttonStyle(.glass)
                        .buttonBorderShape(.circle)
                }
                Spacer()
                Button("Load 100 More") {}
                    .buttonStyle(.glassProminent)
                    .controlSize(.large)
                    .disabled(!isConnected)
            }
            .padding(.bottom, 20)
        }
    }
}

/// Small glass capsule for a count or quota.
struct CountPill: View {
    let symbol: String
    let text: String

    var body: some View {
        Label(text, systemImage: symbol)
            .font(.callout)
            .foregroundStyle(.secondary)
            .monospacedDigit()
            .contentTransition(.numericText())
            .animation(.snappy, value: text)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .glassEffect(.regular, in: .capsule)
            .fixedSize()
    }
}

struct GameResultRow<Actions: View>: View {
    let game: SteamGame
    @ViewBuilder var actions: Actions

    var body: some View {
        HStack(spacing: 16) {
            Artwork(url: game.headerImageURL, width: 120)
            VStack(alignment: .leading, spacing: 3) {
                Text(game.name).font(.headline)
                Text("App \(String(game.appID))")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            actions
        }
        .padding(12)
        .glassEffect(.regular, in: .rect(cornerRadius: 24))
        .hoverLift()
    }
}

// MARK: - Fixes

struct FixesView: View {
    @State private var query = ""
    @State private var tag = ""
    @State private var myGamesOnly = false
    @State private var showNativeMac = false
    @State private var fixes: [FixEntry] = []
    @State private var availableTags = [
        "Generic", "Online Fix", "Rockstar Games",
        "SteamTools Achievements Fix", "Ubisoft", "voices38 (crack)",
    ]
    @State private var totalCount: Int? = nil
    @State private var statusText = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 8) {
                StatusDot(kind: statusText.isEmpty ? .inactive : .ok)
                ValueText(value: statusText)
                    .font(.callout)
                Spacer()
                Button("Open lua.tools", systemImage: "safari") {}
                    .buttonStyle(.glass)
                Button("Refresh", systemImage: "arrow.clockwise") {}
                    .buttonStyle(.glass)
            }

            GlassSearchField(prompt: "Search fixes by game name or App ID", text: $query)

            HStack(spacing: 14) {
                Picker("Tag", selection: $tag) {
                    Text("All tags").tag("")
                    ForEach(availableTags, id: \.self) { Text($0).tag($0) }
                }
                .labelsHidden()
                .pickerStyle(.menu)
                .fixedSize()

                Toggle("My games", isOn: $myGamesOnly)
                Toggle("Show native macOS", isOn: $showNativeMac)
                Spacer()
                Text("\(fixes.count) of \(totalCount.map(String.init) ?? "—") games")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .animation(.snappy, value: fixes.count)
            }
            .toggleStyle(.checkbox)

            if fixes.isEmpty {
                GlassEmptyState(symbol: "cross.case", title: "No Fixes", message: "Refresh to load the latest fixes.") {
                    Button("Refresh") {}
                        .buttonStyle(.glass)
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(fixes) { FixRow(fix: $0) }
                    }
                    .padding(.bottom, 20)
                }
                .scrollContentBackground(.hidden)
            }
        }
        .padding(.horizontal, 32)
        .padding(.top, 24)
        .frame(maxWidth: 900)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

struct FixRow: View {
    let fix: FixEntry

    var body: some View {
        HStack(spacing: 16) {
            Artwork(url: fix.headerImageURL, width: 128)
            VStack(alignment: .leading, spacing: 6) {
                Text(fix.name).font(.headline).lineLimit(1)
                HStack(spacing: 6) {
                    Text("\(fix.fixCount) \(fix.fixCount == 1 ? "fix" : "fixes")")
                    Text("·")
                    Text("App \(String(fix.appID))")
                }
                .font(.callout)
                .foregroundStyle(.secondary)
                if !fix.tags.isEmpty {
                    HStack(spacing: 6) {
                        ForEach(fix.tags.prefix(4), id: \.self) { tag in
                            Text(tag)
                                .font(.caption.weight(.medium))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(.primary.opacity(0.08), in: .capsule)
                        }
                    }
                    .lineLimit(1)
                }
            }
            Spacer(minLength: 12)
            Button("View") {}
                .buttonStyle(.glass)
        }
        .padding(12)
        .glassEffect(.regular, in: .rect(cornerRadius: 24))
        .hoverLift()
    }
}

// MARK: - Import Apps

struct ImportAppsView: View {
    @State private var queued: [URL] = []
    @State private var isTargeted = false

    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 18) {
                GlassIcon(symbol: "arrow.down.doc", size: 84, tint: isTargeted ? .accentColor : nil)
                VStack(spacing: 6) {
                    Text("Drop Zips, Folders, or .lua Files")
                        .font(.title3.weight(.semibold))
                    Text("or choose them from disk")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
                Button("Choose Files…") {}
                    .buttonStyle(.glass)
                    .controlSize(.large)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                RoundedRectangle(cornerRadius: 34)
                    .strokeBorder(
                        isTargeted ? AnyShapeStyle(Color.accentColor) : AnyShapeStyle(.primary.opacity(0.18)),
                        style: StrokeStyle(lineWidth: 1.5, dash: [8, 6])
                    )
            }
            .glassEffect(.regular, in: .rect(cornerRadius: 34))

            if !queued.isEmpty {
                GlassCard {
                    ForEach(Array(queued.enumerated()), id: \.offset) { index, url in
                        if index > 0 { RowDivider() }
                        GlassRow(title: url.lastPathComponent, subtitle: url.deletingLastPathComponent().path) {
                            Button("Remove", systemImage: "xmark") {}
                                .labelStyle(.iconOnly)
                                .buttonStyle(.borderless)
                        }
                    }
                }
            }
        }
        .padding(32)
        .padding(.bottom, 60)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            GlassActionBar {
                Button("Clear") {}
                    .buttonStyle(.glass)
                    .disabled(queued.isEmpty)
                Button("Import") {}
                    .buttonStyle(.glassProminent)
                    .disabled(queued.isEmpty)
            }
        }
    }
}

// MARK: - Apps

struct AppsView: View {
    @State private var apps: [InstalledApp] = []
    @State private var thumbnailWidth: Double = 200
    @State private var expanded: Set<Int> = []

    var body: some View {
        Group {
            if apps.isEmpty {
                GlassEmptyState(symbol: "square.grid.2x2", title: "No Apps", message: "Apps you add from the Store or Import Apps show up here.")
            } else {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(apps) { app in
                            AppRow(app: app, thumbnailWidth: thumbnailWidth, isExpanded: expandedBinding(app.id))
                        }
                    }
                    .padding(.horizontal, 32)
                    .padding(.vertical, 24)
                    .frame(maxWidth: 900)
                    .frame(maxWidth: .infinity)
                }
                .scrollContentBackground(.hidden)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: "photo").font(.caption)
                Slider(value: $thumbnailWidth.animation(.spring(duration: 0.35, bounce: 0.2)), in: 120...340, step: 20)
                    .frame(width: 180)
                Image(systemName: "photo").font(.title3)
            }
            .foregroundStyle(.secondary)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .glassEffect(.regular.interactive(), in: .capsule)
            .padding(.bottom, 20)
        }
    }

    private func expandedBinding(_ id: Int) -> Binding<Bool> {
        Binding(
            get: { expanded.contains(id) },
            set: { if $0 { expanded.insert(id) } else { expanded.remove(id) } }
        )
    }
}

struct AppRow: View {
    let app: InstalledApp
    let thumbnailWidth: CGFloat
    @Binding var isExpanded: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.snappy) { isExpanded.toggle() }
            } label: {
                HStack(spacing: 16) {
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.secondary)
                        .rotationEffect(.degrees(isExpanded ? 90 : 0))
                    Artwork(url: app.headerImageURL, width: thumbnailWidth, cornerRadius: 16)
                    Text(app.name).font(.headline)
                    Spacer()
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .padding(12)

            if isExpanded {
                VStack(spacing: 0) {
                RowDivider()
                // Per-app details / controls go here.
                HStack(spacing: 10) {
                    Text("App \(String(app.appID))")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button("Reveal in Finder", systemImage: "folder") {}
                        .buttonStyle(.glass)
                    Button("Remove", systemImage: "trash", role: .destructive) {}
                        .buttonStyle(.glass)
                }
                .padding(14)
                }
                .transition(.opacity.combined(with: .offset(y: -8)))
            }
        }
        .clipShape(.rect(cornerRadius: 26))
        .glassEffect(.regular, in: .rect(cornerRadius: 26))
        .hoverLift()
    }
}
