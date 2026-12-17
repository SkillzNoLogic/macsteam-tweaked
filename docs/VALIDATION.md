# Release validation — 1.2.0

Validated on Apple silicon, Xcode 27.1 / Swift 6.4, December 17, 2026.

- Unified Swift release and updated native macSteam dylib builds: passed.
- OnlineFix and CloudRedirect runtime builds staged in the app bundle: passed; CloudRedirect dylib and credential helper verified universal (x86_64 + arm64) and Steam launches cleanly with the x86_64 launcher.
- Packaged --validate-bundle: passed, including onlinefix.dylib, 7zz, CloudRedirect runtime/credentials and hubcap-store.js.
- macSteam C probes (`make -C macsteam-main test`): passed.
- Component version and runtime alignment (NotProton 1.3.1, MacGameFix 2.1.1): passed; Info.plist carries both versions.
- UI smoke test across all macSteam, OnlineFix, NotProton and MacGameFix pages at 920x680 and 1120x800: passed.
- Hubcap store bridge command-line helper stayed alive and created its bridge lock in a throwaway home: passed.
- Bundle update feed URL, public key and version: verified.
- Ad hoc signature and DMG integrity: verified.

CrossOver download/install UI compiled; no 700 MB download or installation was performed on user data. Live achievements, Steam modification, game launch, Store/OnlineFix network sign-in, controllers and recomp were not exercised. Visual inspection remains unavailable. This release is not notarized.
