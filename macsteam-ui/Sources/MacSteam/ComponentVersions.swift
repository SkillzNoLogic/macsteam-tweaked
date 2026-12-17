import MacGameFixCore
import NotProtonCore
import SwiftUI

/// The component versions this build carries, and the newest each project has released. It only reads:
/// the two are pinned as a pair that works together, so a newer one comes with a newer build of this app.
@MainActor
final class ComponentVersions: ObservableObject {
    static let shared = ComponentVersions()

    struct Component: Identifiable {
        let name: String
        let repository: String
        let version: String
        var id: String { name }
        var releases: URL { URL(string: "https://github.com/\(repository)/releases")! }
    }
    let components = [
        Component(name: "NotProton", repository: "NotProtonNot/NotProton", version: NotProtonIntegration.version),
        Component(name: "MacGameFix", repository: "MathiasKowoll/MacGameFix", version: MacGameFixIntegration.version),
    ]
    @Published private(set) var lines: [String: String] = [:]
    @Published private(set) var checking = false

    func check() {
        guard !checking else { return }
        checking = true
        Task {
            for component in components {
                do {
                    let newest = try await Self.newest(component.repository)
                    let newer = newest.compare(component.version, options: .numeric) == .orderedDescending
                    lines[component.name] = newer ? "\(newest) is out; it comes with a later version of this app" : "Up to date"
                } catch {
                    lines[component.name] = "Could not check: \(error.localizedDescription)"
                }
            }
            checking = false
        }
    }

    private static func newest(_ repository: String) async throws -> String {
        struct Release: Decodable { let tag_name: String }
        let url = URL(string: "https://api.github.com/repos/\(repository)/releases/latest")!
        let (data, response) = try await URLSession.shared.data(from: url)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
        let tag = try JSONDecoder().decode(Release.self, from: data).tag_name
        return tag.hasPrefix("v") ? String(tag.dropFirst()) : tag
    }
}

struct ComponentVersionsSection: View {
    @ObservedObject private var versions = ComponentVersions.shared

    var body: some View {
        Section("Components") {
            ForEach(versions.components) { component in
                LabeledContent {
                    Link("Releases", destination: component.releases)
                } label: {
                    Text("\(component.name) \(component.version)")
                    if let line = versions.lines[component.name] { Text(line) }
                }
            }
            Button("Check Components") { versions.check() }.disabled(versions.checking)
        }
    }
}
