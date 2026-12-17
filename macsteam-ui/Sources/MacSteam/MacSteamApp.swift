import AppKit
import SwiftUI
import NotProtonCore
import MacSteamCore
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
    func applicationWillFinishLaunching(_ notification: Notification) {
        // Before the first view: the model's setup must not run inside a view update.
        MacGameFixIntegration.prepare()
    }
    func applicationDidFinishLaunching(_ notification: Notification) {
        if UISmokeTest.folder == nil { AppUpdater.shared.start() }
        BridgeplayFiles.protectAtLaunch()
        NotProtonIntegration.start()
        MacSteamIntegration.start()
        NSApp.setActivationPolicy(.regular)
        NSApp.activate()
        UISmokeTest.startIfAsked()
    }
}

@main
enum UnifiedLaunch {
    static func main() {
        if CommandLine.arguments.contains("--validate-bundle") {
            do {
                try NotProtonIntegration.validateResources()
                let resources = Bundle.main.resourceURL!
                for name in ["macsteam.dylib", "onlinefix.dylib", "7zz", "signatures", "games.json", "modules.json", "plugins.json", "fans", "runtime/cloud_redirect.dylib", "runtime/cloud_redirect_credentials"] {
                    guard FileManager.default.fileExists(atPath: resources.appendingPathComponent(name).path) else {
                        throw NSError(domain: "BundleValidation", code: 1, userInfo: [NSLocalizedDescriptionKey: "Missing resource: " + name])
                    }
                }
                let macSteamBundle = Bundle.main.url(forResource: "MacSteamComponents_MacSteamCore", withExtension: "bundle")
                guard let hubcap = macSteamBundle?.appendingPathComponent("Contents/Resources/hubcap-store.js"),
                      FileManager.default.fileExists(atPath: hubcap.path) else {
                    throw NSError(domain: "BundleValidation", code: 1, userInfo: [NSLocalizedDescriptionKey: "Missing resource: hubcap-store.js"])
                }
                print("Unified bundle resources validated")
            } catch {
                FileHandle.standardError.write(Data((error.localizedDescription + "\n").utf8))
                exit(1)
            }
            return
        }
        if NotProtonIntegration.handleCommand() { return }
        if MacSteamIntegration.handleCommand() { return }
        if MacGameFixIntegration.handleCommand() { return }
        MacSteamApp.main()
    }
}
