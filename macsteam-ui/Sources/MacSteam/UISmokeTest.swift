import AppKit

/// Opens each NotProton and MacGameFix page at two window sizes and checks that it stays inside the window.
/// Run by scripts/ui-smoke-test.sh, which points the app at a throwaway home.
@MainActor
enum UISmokeTest {
    static let folder = ProcessInfo.processInfo.environment["MACSTEAM_UI_SMOKE"].map { URL(fileURLWithPath: $0) }
    static var select: ((Page) -> Void)?

    static func startIfAsked() {
        guard let folder else { return }
        Task {
            let start = ContinuousClock.now
            while select == nil || !NSApp.windows.contains(where: \.canBecomeMain), ContinuousClock.now - start < .seconds(20) {
                try? await Task.sleep(for: .milliseconds(100))
            }
            print("window after \(ContinuousClock.now - start)")
            try? await Task.sleep(for: .seconds(1))
            guard let window = NSApp.windows.first(where: \.canBecomeMain), let select else {
                print("FAIL no window", NSApp.windows, NSApp.isActive); exit(1)
            }
            var failed = false
            let pages = [.store, .fixes, .importApps, .apps, .myGames, .addGames,
                         .install, .repairSteam, .settings, .cloudSaves, .achievements, .updates]
                + SidebarSection.notProton.pages + SidebarSection.macGameFix.pages
            for size in [NSSize(width: 920, height: 680), NSSize(width: 1120, height: 800)] {
                window.setContentSize(size)
                try? await Task.sleep(for: .milliseconds(300))
                let expected = window.frame.size
                for page in pages {
                    select(page)
                    try? await Task.sleep(for: .milliseconds(900))
                    let root = window.contentView!
                    let overflow = tallest(root) > root.bounds.height + 1
                    let ok = window.frame.size == expected && !overflow
                    failed = failed || !ok
                    print("\(ok ? "ok  " : "FAIL") \(Int(size.width)) \(page.rawValue) window \(window.frame.size) content \(tallest(root))")
                    // screencapture draws the materials; it needs Screen Recording for the terminal.
                    let shot = Process()
                    shot.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
                    shot.arguments = ["-x", "-o", "-l\(window.windowNumber)", folder.appendingPathComponent("\(Int(size.width))-\(page.rawValue).png").path]
                    try? shot.run()
                    while shot.isRunning { try? await Task.sleep(for: .milliseconds(20)) }
                }
            }
            // Fast switching: the transition, and work a page started, must outlive it.
            for _ in 0..<15 {
                for page in pages { select(page); try? await Task.sleep(for: .milliseconds(25)) }
            }
            try? await Task.sleep(for: .seconds(1))
            print(failed ? "FAILED" : "PASSED")
            exit(failed ? 1 : 0)
        }
    }

    /// The tallest view that nothing scrolls (a KeyViewProxy is the sidebar's scrolled content).
    private static func tallest(_ view: NSView) -> CGFloat {
        if String(describing: type(of: view)) == "KeyViewProxy" { return 0 }
        if view is NSScrollView { return view.frame.height }
        return view.subviews.map(tallest).reduce(view.frame.height, max)
    }
}
