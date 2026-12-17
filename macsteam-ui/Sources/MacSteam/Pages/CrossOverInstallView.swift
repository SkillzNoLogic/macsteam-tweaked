import AppKit
import SwiftUI

struct CrossOverInstallView: View {
    @ObservedObject private var installer = CrossOverInstaller.shared
    var body: some View {
        Form {
            Section("Install CrossOver") {
                TextField("Version", text: $installer.version).disabled(installer.busy)
                Text(installer.message).textSelection(.enabled)
                HStack {
                    Button("Download and Install…") { installer.start() }.disabled(installer.busy)
                    if installer.busy {
                        ProgressView().controlSize(.small)
                        Button("Cancel") { installer.cancel() }
                    }
                    Link("Versions", destination: URL(string: "https://www.codeweavers.com/crossover/changelog")!)
                    Link("Buy or activate", destination: URL(string: "https://www.codeweavers.com/store")!)
                }
            }
            Section("Don't own CrossOver?") {
                Text("Open Bridgeplay in the sidebar. It has a free engine and needs no license.")
            }
            Section("Next step") {
                Text("After installation, open CrossOver to finish setup, then use NotProton Status to configure its compatibility tool. Existing installations are preserved.")
                Button("Open CrossOver") { installer.open() }
            }
        }.formStyle(.grouped)
    }
}

/// One for the app, so a download keeps its progress and its Cancel when the page is left.
@MainActor
final class CrossOverInstaller: ObservableObject {
    static let shared = CrossOverInstaller()
    @Published var version = "26.3.0"
    @Published private(set) var busy = false
    @Published private(set) var message = "Downloads the official CodeWeavers trial. Activate with your CrossOver account or license."
    private var task: Task<Void, Never>?
    private var installed: URL?

    func start() {
        guard !busy else { return }
        task = Task { await install() }
    }
    func cancel() { task?.cancel() }

    func open() {
        guard let app = installed ?? NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.codeweavers.CrossOver") else {
            message = "CrossOver was not found on this Mac. Install it first."; return
        }
        NSWorkspace.shared.open(app)
    }

    private func install() async {
        guard version.range(of: #"^\d+\.\d+(\.\d+)?$"#, options: .regularExpression) != nil else {
            message = "Enter a release number such as 26.3.0."; return
        }
        busy = true
        defer { busy = false }
        do {
            message = "Downloading CrossOver \(version) from CodeWeavers…"
            let downloaded = try await CrossOverDownload.fetch(version: version)
            defer { try? FileManager.default.removeItem(at: downloaded.deletingLastPathComponent()) }
            try Task.checkCancellation()
            message = "Verifying CodeWeavers signature…"
            try await CrossOverDownload.verify(downloaded)
            try Task.checkCancellation()
            let picker = NSOpenPanel()
            picker.title = "Choose where to install CrossOver"
            picker.prompt = "Install Here"
            picker.canChooseFiles = false
            picker.canChooseDirectories = true
            picker.directoryURL = URL(fileURLWithPath: "/Applications")
            guard await picker.begin() == .OK, let folder = picker.url else { message = "Installation cancelled."; return }
            let target = folder.appendingPathComponent("CrossOver.app")
            guard !FileManager.default.fileExists(atPath: target.path) else {
                message = "CrossOver already exists there. Choose another folder to preserve that installation."; return
            }
            message = "Installing CrossOver…"
            try await Task.detached { try FileManager.default.copyItem(at: downloaded, to: target) }.value
            installed = target
            message = "Installed in \(target.path). Open CrossOver to start the trial or activate your license."
        } catch is CancellationError { message = "Installation cancelled." }
        catch { message = error.localizedDescription }
    }
}

nonisolated enum CrossOverDownload {
    static func fetch(version: String) async throws -> URL {
        let url = URL(string: "https://media.codeweavers.com/pub/crossover/cxmac/demo/crossover-\(version).zip")!
        let (archive, response) = try await URLSession.shared.download(from: url)
        guard let response = response as? HTTPURLResponse, response.statusCode == 200,
              response.url?.scheme == "https", response.url?.host == "media.codeweavers.com" else {
            throw failure("CodeWeavers did not return this version. Check the release number.")
        }
        let work = FileManager.default.temporaryDirectory.appendingPathComponent("macSteam-CrossOver-" + UUID().uuidString)
        try FileManager.default.createDirectory(at: work, withIntermediateDirectories: true)
        do {
            try await run("/usr/bin/ditto", ["-x", "-k", archive.path, work.path])
            let app = work.appendingPathComponent("CrossOver.app")
            guard FileManager.default.fileExists(atPath: app.appendingPathComponent("Contents/Info.plist").path) else {
                throw failure("The archive did not contain CrossOver.app.")
            }
            return app
        } catch { try? FileManager.default.removeItem(at: work); throw error }
    }
    static func verify(_ app: URL) async throws {
        try await run("/usr/bin/codesign", ["--verify", "--deep", "--strict", app.path])
        try await run("/usr/sbin/spctl", ["--assess", "--type", "execute", app.path])
        // The vendor name must be certified by Apple's Developer ID chain.
        let details = try await output("/usr/bin/codesign", ["-dv", "--verbose=4", app.path])
        guard details.contains("Authority=Developer ID Application: CodeWeavers") else {
            throw failure("This app is not signed by CodeWeavers.")
        }
    }
    static func failure(_ text: String) -> NSError {
        NSError(domain: "CrossOverInstaller", code: 1, userInfo: [NSLocalizedDescriptionKey: text])
    }
    static func run(_ executable: String, _ args: [String]) async throws { _ = try await output(executable, args) }
    static func output(_ executable: String, _ args: [String]) async throws -> String {
        try await Task.detached {
            let process = Process(), pipe = Pipe()
            process.executableURL = URL(fileURLWithPath: executable); process.arguments = args
            process.standardOutput = pipe; process.standardError = pipe
            try process.run()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            process.waitUntilExit()
            let text = String(decoding: data, as: UTF8.self)
            guard process.terminationStatus == 0 else { throw failure(text) }
            return text
        }.value
    }
}
