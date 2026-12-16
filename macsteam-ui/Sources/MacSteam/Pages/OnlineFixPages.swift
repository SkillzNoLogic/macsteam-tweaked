import SwiftUI

// MARK: - My Games

struct MyGamesView: View {
    @State private var games: [OnlineFixGame] = []

    var body: some View {
        Group {
            if games.isEmpty {
                VStack(alignment: .leading, spacing: 0) {
                    header
                        .padding(.horizontal, 32)
                        .padding(.top, 28)
                    GlassEmptyState(
                        symbol: "gamecontroller",
                        title: "No Games Yet",
                        message: "Add a game and OnlineFix will route it on launch."
                    )
                }
            } else {
                PageScroll(maxWidth: 860) {
                    header
                    VStack(spacing: 12) {
                        ForEach(games) { OnlineFixGameRow(game: $0) }
                    }
                }
            }
        }
    }

    private var header: some View {
        PageHeader(title: "My Games", subtitle: "Games OnlineFix routes on launch. Patches apply per game.")
    }
}

struct OnlineFixGameRow: View {
    let game: OnlineFixGame

    var body: some View {
        HStack(spacing: 18) {
            Artwork(url: game.headerImageURL, width: 160, cornerRadius: 16)
            VStack(alignment: .leading, spacing: 4) {
                Text(game.name).font(.headline)
                Text("App \(String(game.appID))")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                if !game.patches.isEmpty {
                    Text("Patches: " + game.patches.joined(separator: ", "))
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                if let warning = game.warning {
                    Label(warning, systemImage: "exclamationmark.triangle.fill")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.orange)
                        .padding(.top, 2)
                }
            }
            Spacer(minLength: 12)
            GlassEffectContainer(spacing: 8) {
                HStack(spacing: 8) {
                    Button("Patches", systemImage: "slider.horizontal.3") {}
                    Button("Remove", systemImage: "trash", role: .destructive) {}
                }
                .labelStyle(.iconOnly)
                .buttonStyle(.glass)
                .buttonBorderShape(.circle)
                .controlSize(.large)
            }
        }
        .padding(14)
        .glassEffect(.regular, in: .rect(cornerRadius: 28))
        .hoverLift()
    }
}

// MARK: - Add Games

struct AddGamesView: View {
    @State private var query = ""
    @State private var results: [SteamGame] = []
    @State private var manualAppID = ""
    @State private var manualName = ""

    var body: some View {
        PageScroll(maxWidth: 820) {
            PageHeader(title: "Find your game", subtitle: "Search Steam or enter an AppID. The game doesn't need to be installed.")

            GlassSearchField(prompt: "Game name or AppID", text: $query, large: true) {}

            if results.isEmpty {
                GlassEmptyState(
                    symbol: "magnifyingglass",
                    title: "Search for a game",
                    message: "Find a game by name, or add it using its Steam AppID."
                )
                .frame(height: 260)
            } else {
                VStack(spacing: 10) {
                    ForEach(results) { game in
                        GameResultRow(game: game) {
                            Button("Add Game") {}
                                .buttonStyle(.glassProminent)
                        }
                    }
                }
            }

            GlassSection(title: "Add by AppID", footer: "If search doesn't find it, enter the Steam AppID directly. The name is optional.") {
                HStack(spacing: 10) {
                    InsetField(prompt: "AppID", text: $manualAppID)
                        .frame(width: 140)
                    InsetField(prompt: "Name (optional)", text: $manualName)
                    Button("Add Game") {}
                        .buttonStyle(.glassProminent)
                        .disabled(manualAppID.isEmpty)
                }
                .padding(16)
            }
        }
    }
}
