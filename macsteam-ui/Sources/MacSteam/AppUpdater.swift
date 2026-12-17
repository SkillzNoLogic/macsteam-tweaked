import AppKit
import Sparkle
import SwiftUI

@MainActor
final class AppUpdater: ObservableObject {
    static let shared = AppUpdater()
    private let controller = SPUStandardUpdaterController(
        startingUpdater: false, updaterDelegate: nil, userDriverDelegate: nil)
    func start() {
        guard Bundle.main.bundleURL.pathExtension == "app" else { return }
        controller.startUpdater()
    }
    func check() { controller.checkForUpdates(nil) }
    var automaticChecks: Bool {
        get { controller.updater.automaticallyChecksForUpdates }
        set { controller.updater.automaticallyChecksForUpdates = newValue }
    }
}

struct UpdateSettingsView: View {
    @State private var automatic = AppUpdater.shared.automaticChecks
    var body: some View {
        Form {
            Section("macSteam Tweaked updates") {
                Text("Installed version: " + (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "Development"))
                Toggle("Automatically check for updates", isOn: $automatic)
                    .onChange(of: automatic) { _, value in AppUpdater.shared.automaticChecks = value }
                Button("Check for Updates…") { AppUpdater.shared.check() }
                Text("Updates are verified with this app’s Sparkle signing key and downloaded from SkillzNoLogic/macsteam-tweaked.")
                    .foregroundStyle(.secondary)
            }
            ComponentVersionsSection()
        }.formStyle(.grouped)
    }
}
