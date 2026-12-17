// Public surface the combined app uses to host NotProton.
import AppKit
import SwiftUI

public enum NotProtonEmbed {
    public enum Screen: String, CaseIterable, Hashable, Sendable {
        case status
        case prefixes
        case backups
        case plugins

        public var title: String { rawValue.capitalized }
    }

    public struct InstallResult: Sendable {
        public let succeeded: Bool
        public let message: String
    }

    @MainActor
    public static func start() {
        NotProtonIntegration.start()
    }

    @MainActor
    public static func view(for screen: Screen) -> AnyView {
        let page: NotProtonPage = switch screen {
        case .status: .status
        case .prefixes: .prefixes
        case .backups: .backups
        case .plugins: .plugins
        }
        return AnyView(NotProtonPanel(page: page))
    }

    @MainActor
    public static func didLeave(_ screen: Screen) {
        if screen != .status { NotProtonIntegration.prefixes.forgetOutcome() }
    }

    /// Runs NotProton's normal Install: stages the components, installs
    /// notproton.dylib into Steam next to any macSteam dylib, and sets up the
    /// CrossOver compatibility tool when CrossOver is installed and activated.
    @MainActor
    public static func installIntoSteam() async -> InstallResult {
        let status = NotProtonIntegration.status
        if status.isBusy {
            return InstallResult(
                succeeded: false,
                message: "NotProton is busy with another task. Wait for it to finish, then try again."
            )
        }
        await status.refresh()
        await status.installIntoSteam()
        if let failure = status.failure {
            return InstallResult(succeeded: false, message: failure)
        }
        return InstallResult(succeeded: true, message: status.outcome ?? "")
    }
}

/// Public entry point for hosts that own the process entry point: handles
/// NotProton's command-line modes (prefix rebuild, remove everything) and
/// returns immediately on a normal launch.
public enum NotProtonLaunch {
    public static func handleCommandLineModes() {
        let args = CommandLine.arguments.dropFirst()
        guard args.first == RebuildPrefixCommand.flag || args.contains(RemoveEverythingCommand.flag) else { return }
        Launch.main()
    }
}
