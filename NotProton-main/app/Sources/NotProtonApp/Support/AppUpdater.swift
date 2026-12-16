import Sparkle

@MainActor
final class AppUpdater {

    private let controller: SPUStandardUpdaterController

    init() {
        #if DEBUG || MACSTEAM_INTEGRATED
        let scheduling = false
        #else
        let scheduling = true
        #endif
        controller = SPUStandardUpdaterController(
            startingUpdater: scheduling,
            updaterDelegate: nil,
            userDriverDelegate: nil
        )
    }

    func check() {
        #if !DEBUG && !MACSTEAM_INTEGRATED
        controller.checkForUpdates(nil)
        #endif
    }
}
