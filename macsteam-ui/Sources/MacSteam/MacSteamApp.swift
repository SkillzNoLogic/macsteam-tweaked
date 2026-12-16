import AppKit
import SwiftUI
import NotProtonCore
import MacGameFixCore

struct MacSteamApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup("macSteam") {
            RootView()
                .frame(minWidth: 920, minHeight: 620)
        }
        .defaultSize(width: 1120, height: 760)
        .windowResizability(.contentMinSize)
        .windowToolbarStyle(.unified)
        .commands {
            CommandGroup(after: .appInfo) {
                Button("Check for Updates…") { AppUpdater.shared.check() }
            }
        }
    }
}

/// Lets the app run as a normal foreground app when launched with `swift run`.
final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        MacGameFixIntegration.shouldTerminate(sender)
    }
    func applicationDidFinishLaunching(_ notification: Notification) {
        AppUpdater.shared.start()
        NotProtonIntegration.start()
        NSApp.setActivationPolicy(.regular)
        NSApp.activate()
    }
}

@main
enum UnifiedLaunch {
    static func main() {
        if CommandLine.arguments.contains("--validate-bundle") {
            do {
                try NotProtonIntegration.validateResources()
                let resources = Bundle.main.resourceURL!
                for name in ["macsteam.dylib", "signatures", "games.json", "modules.json", "plugins.json", "fans"] {
                    guard FileManager.default.fileExists(atPath: resources.appendingPathComponent(name).path) else {
                        throw NSError(domain: "BundleValidation", code: 1, userInfo: [NSLocalizedDescriptionKey: "Missing resource: " + name])
                    }
                }
                print("Unified bundle resources validated")
            } catch {
                FileHandle.standardError.write(Data((error.localizedDescription + "\n").utf8))
                exit(1)
            }
            return
        }
        if NotProtonIntegration.handleCommand() { return }
        if MacGameFixIntegration.handleCommand() { return }
        MacSteamApp.main()
    }
}
