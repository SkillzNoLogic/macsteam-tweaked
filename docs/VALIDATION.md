# Release validation — 1.2.2

Validated on Apple silicon, Xcode 27.1 / Swift 6.4, December 17, 2026.

- Unified Swift release and native macSteam dylib builds: passed.
- OnlineFix and CloudRedirect runtime builds staged in the app bundle: passed; CloudRedirect dylib and credential helper verified universal (x86_64 + arm64).
- Packaged `--validate-bundle`: passed, including `onlinefix.dylib`, `7zz`, CloudRedirect runtime/credentials and `hubcap-store.js`.
- macSteam C probes (`make -C macsteam-main test`): passed, including OnlineFix routing/config, manifest, license, family and launch-option probes.
- Component version and runtime alignment (NotProton 1.3.1, MacGameFix 2.1.1): passed; Info.plist carries both versions.
- UI smoke test across all macSteam, OnlineFix, Bridgeplay, NotProton and MacGameFix pages at 920x680 and 1120x800: passed.
- Hubcap store bridge command-line helper stayed alive and created its bridge lock in a throwaway home; `--onlinefix-sync` exited successfully.
- Live Steam injection verified with macsteam, cloud_redirect and notproton dylibs loaded and OnlineFix hooks active.
- Bridgeplay 0.7.81 release verified: published SHA-256, bundle id/team, Developer ID, notarization, `bridgeplay-proton` marker and Sparkle-signed appcast fallback.
- Bundle update feed URL, public key and version: verified.
- Ad hoc signature and DMG integrity: verified.

CrossOver download/install UI compiled; no 700 MB download or installation was performed on user data. A live Steam switch to Bridgeplay was not performed in order to keep the working macSteam/NotProton/CloudRedirect injection active; live achievements, game launch, Store/OnlineFix network sign-in, controllers and recomp were not exercised. Visual inspection remains unavailable. This release is not notarized.
