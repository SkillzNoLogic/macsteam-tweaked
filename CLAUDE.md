# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

`AGENTS.md` holds the style, naming and PR conventions; this file covers commands and architecture. (AGENTS.md says there is no Git history at the root; there is now. Commit subjects are short and imperative.)

## What this is

One macOS app, "macSteam Tweaked" (Apple silicon, macOS 26+), that combines three upstream projects behind a SwiftUI shell:

- `macsteam-ui/`: the shell and the only executable of the unified app.
- `macsteam-main/`: C dylib injected into Steam, plus its SwiftUI config pages (ported from macSteam-Definitive).
- `NotProton-main/`: Steam Play on macOS through CrossOver (C dylib, run scripts, Wine bridge, SwiftUI app).
- `MacGameFix-main/`: per-game fixes, patched Wine modules, and their app.
- `glass-ui/`, `onlinefix/`, `vendor/cloudredirect/`: local Swift packages for the shared UI and OnlineFix Manager/CloudRedirect pages and runtimes.

Each component still builds standalone and has its own version, license and README. The component `.github/workflows/` are upstream's and do not run from here; only the root `.github/workflows/build.yml` (manual dispatch) does.

## Commands

### Unified app

```sh
./scripts/build-release.sh 1.2.2                      # full build: .app, zip and DMG in dist/
swift build --package-path macsteam-ui -c release     # incremental, once the payload is staged
"dist/macSteam Tweaked.app/Contents/MacOS/MacSteam" --validate-bundle   # what CI checks
scripts/check-components.sh [--online]                 # NotProton and MacGameFix: one version each, and a pair that works
scripts/ui-smoke-test.sh [binary or .app]             # opens each macSteam/OnlineFix/NotProton/MacGameFix page in a throwaway home
python3 scripts/publish-appcast.py 1.2.2 --tag <tag>  # signs the zip, writes appcast.xml
```

`build-release.sh` needs Xcode with Swift 6.2+, CMake and an authenticated `gh`. It downloads SHA-256-pinned upstream NotProton and MacGameFix releases into `.cache/upstream`, and takes the NotProton runtime payload and the MacGameFix resources from those archives. It also runs `scripts/build-onlinefix.sh` and `scripts/build-cloudredirect.sh` to build and stage OnlineFix, `7zz`, CloudRedirect's runtime/credentials and the Hubcap store script in the app bundle. **Local changes to NotProton's dylib, run scripts or bridge, or to MacGameFix's `fixes/` and `engine/`, therefore do not reach the unified app through this script.** Only the Swift sources of those components, the OnlineFix/CloudRedirect runtimes and `macsteam-main`'s dylib and signatures are built from the tree.

`publish-appcast.py` needs the Sparkle private key in the maintainer's Keychain (account `macsteam-tweaked`). The DMG and zip must be on the GitHub release before `appcast.xml` is pushed.

### macsteam-main

```sh
make                     # out/macsteam.dylib; clones and builds pinned Dobby on first run
make test                # all C probes; macsteam-app/Tests does not exist, so the Swift part is skipped
make test-license        # one probe; also test-family, test-launch-options, test-manifest, test-onlinefix
cd macsteam-app && swift build -c release   # standalone source check; the Package.swift references the root packages
cd macsteam-app && bash make_app.sh    # standalone config app; run make first
```

Checks against Valve's shipped client, run from `macsteam-main/`. Without a path they download the live Steam client and cache it in `~/.cache/macsteam-steam`:

```sh
python3 scripts/tests/signatures.py [steamclient.dylib] [--db signatures/macos.arm64/N.json]
python3 scripts/tests/cloud_errors.py [sp.js]         # also library_sharing.py, ui_patch_order.py
```

### NotProton-main

`vendor/dobby` is not in the repo and the Makefile does not clone it. Clone it at the commit in `.github/workflows/app.yml` (`DOBBY_COMMIT`), then:

```sh
make dobby && make       # out/notproton.dylib
make -s envcheck         # one check; the full list is the "hermetic C suites" job in .github/workflows/app.yml
make runcheck scriptcheck                             # shellcheck the scripts
make app-tests                                        # all Swift tests
cd app && swift test --no-parallel --filter PrefixNameTests   # one Swift test class
```

Many checks print "skipped" and exit 0 when an input or tool (node, shellcheck, capstone) is missing, so read the output. `make deploy` writes into the installed Steam.app and `~/Library/Application Support/notproton`.

### MacGameFix-main

```sh
app/build-app.sh                 # standalone app
app/test-automation.sh           # catalogs, agent and updates, offline with a throwaway home
fixes/test-installers.sh         # every folder installer through its life, no game needed
fixes/check-builds.sh            # rebuilds shipped DLLs and compares them with their source
```

Rebuilding the DLLs needs llvm-mingw. `docs/building.md` covers signing, catalogs and how each fix is made.

## Architecture

### How the components join

The root `Package.swift` (`MacSteamComponents`) compiles the component app sources in place as the libraries `MacSteamCore`, `NotProtonCore` and `MacGameFixCore`, and `macsteam-ui/Package.swift` depends on it by path.

- Each component's `Integration.swift` is its only public surface: a `*Panel(page:)` view plus command-line and lifecycle hooks. `macsteam-main`'s `Integration.swift` exposes `MacSteamIntegration` and hosts the real macSteam-Definitive page views (`MacSteamPanel`); `NotProton` and `MacGameFix` expose their panels and compatibility `Embed` surfaces. To expose a new page, extend the page enum there, then `Page`, `SidebarSection` and `PageRouter` in `macsteam-ui/Sources/MacSteam/Navigation.swift`.
- `macsteam-main/macsteam-app/Sources/MacsteamApp` is imported from macSteam-Definitive; its `Integration.swift` is the glue for PageControllers, Hubcap store bridge, OnlineFix routing, ComponentUpdater, Steam repair and LaunchOptionsRepair. Its `Resources/hubcap-store.js` is copied as a SwiftPM resource.
- `MACSTEAM_INTEGRATED` is defined only in the unified build. It removes the components' own entry points and whole-app updaters (the shell's `AppUpdater.swift` is the only app updater). Changes to component Swift code should work with and without it.
- `NotProtonCore` and `MacGameFixCore` provide public `Embed.swift` adapters (`NotProtonEmbed`, `NotProtonLaunch`, `MacGameFixEmbed`) because the upstream combined UI calls them. Keep those adapters when syncing component sources.
- The macSteam pages are now the upstream SwiftUI views: Store (Hubcap/LuaTools), Fixes, Apps, Import, My Games/Add Games (OnlineFix Manager), Install, Repair, Settings and Cloud Saves. The old prototype pages in `macsteam-ui/Sources/MacSteam/Pages/` are only fallback/dead code.
- `MacGameFixCore` lists its source files explicitly in the root `Package.swift`; a new Swift file in `MacGameFix-main/app/` must be added there.
- The shell destroys a page's view when another is selected, so state that must outlive it (a running install) belongs in a shared model, not `@State`.
- Never call `waitUntilExit()` on the main thread: it runs the run loop and SwiftUI re-enters. MacGameFix uses `Process.waitForExit()` (`Core.swift`).
- NotProton's source must be the same release as the payload `build-release.sh` pins, never its `main`: the app offers what the dylib and run script must support. When updating, change the pins, the source trees and the `MACSTEAM_INTEGRATED` version strings together, then run `scripts/check-components.sh`.
- Bridgeplay (`Pages/BridgeplayView.swift`) is a NotProton fork that stays a separate app. It deploys its own `notproton.dylib` into Steam under the same name, so only one of the two is active; tell them apart by the string `bridgeplay-proton` in the file. On its first start it moves `~/Library/Application Support/notproton` into `bridgeplay` unless `bridgeplay/.migrated-3.0.0` says `done`, so `BridgeplayFiles.keepApart()` must run before it is opened. It has no plugin host; MacGameFix refuses plugin fixes for games on a `bridgeplay*` tool (`Core.swift`). Its installer rejects any other dylib in Steam's `DYLD_INSERT_LIBRARIES`, so `BridgeplaySteam.clearInjection()` removes that list first (restoring it if a switch fails) and `BridgeplayView` uses that before first setup and switching; Bridgeplay download falls back to its Sparkle-signed appcast when GitHub's API is rate-limited.
- Language modes differ: MacSteamCore and MacGameFixCore are Swift 5, NotProtonCore is Swift 6, and macsteam-ui defaults to MainActor isolation.
- `UnifiedLaunch.main` in `MacSteamApp.swift` handles `--validate-bundle`, then offers the arguments to macSteam, NotProton and MacGameFix, before starting the UI. The components relaunch the executable with such flags for background work (`--hubcap-store-bridge`, `--onlinefix-sync`, `--install-cloud-redirect`, `--mgf-agent`, etc.).
- OnlineFix and CloudRedirect runtime dylibs are built from local sources and installed into Steam by the normal Install flow; `--validate-bundle` checks them and `hubcap-store.js`.

### Injected dylibs (macsteam and NotProton)

Both dylibs share a design: `core/loader.c` runs as a constructor, waits for `steamclient.dylib`, resolves functions through `resolver/` (byte patterns with string or reference anchors as fallback) from a JSON signature database, and installs Dobby hooks from `hooks/`. Feature logic sits in `feats/`. Prefixes are `sx_` in macsteam and `np_` in NotProton. The code is parallel but not shared, so a resolver fix may be needed in both.

Specific to macsteam:

- Signature files are `signatures/macos.arm64/<steam build>.json`. The loader picks the one for the running build and falls back to the newest. A Steam update usually means adding a file and running `signatures.py`.
- A hook module is registered in `g_modules` in `src/hooks/hooks.c`, and new C files go in `SRCS` in the Makefile.
- The dylib does nothing unless the process is `steam_osx`.
- Steam's UI bundle `sp.js` is patched on disk at load. The order of the patch calls in `sx_init` matters (the cloud-error patch goes after the other `sp.js` patches); `ui_patch_order.py` enforces it.
- Config is `~/Library/Application Support/macsteam/config.yaml`, written by the Swift app (`MacsteamConfig.swift`) and read by `src/config/config.c`; keep both in step. `make test-onlinefix` checks a Swift-written file against the C reader. OnlineFix routing and launch-option assignments are merged into the same config by `Integration.swift`; `launch_options.c` parses the `WINEDLLOVERRIDES` env form.
- Upstream macSteam-Definitive updates are imported manually; keep our vtable-based `family.c` fix and matching probe when syncing (`git diff` against upstream before copying `family.c`).
- For debugging: `MACSTEAM_DISABLE` and `MACSTEAM_PASSTHROUGH` (comma-separated hook names), `MACSTEAM_SIG`, `MACSTEAM_CONFIG`, `MACSTEAM_LOG_LEVEL`.
- The version is in `src/version.h` and repeated in `scripts/build-release.sh` (`macsteam.dylib.version`).

Specific to NotProton:

- `dylib/feats/compat_run.sh` is the script Steam runs to launch a game through CrossOver. It is embedded into the dylib as a generated header and also shipped as `payload/run`. Most `dylib/tests/*check.sh` scripts test it.
- Plugin conf files have two readers, `feats/conf.c` and the normaliser in `compat_run.sh`, which must agree. `make conf-fixtures` and `make confcheck` test both on one corpus.
- `lsteamclient/` and `steam-shim/` are ports of Proton components built against Wine trees (`make bridge`). `ntdll-patch/` patches the app's own copy of CrossOver, under `~/Library/Application Support/notproton/runners/`, so that lsteamclient loads.
- `CONTRIBUTING.md` asks for short comments, only where the code is complex.

### MacGameFix

- A fix is one `fixes/install-*.sh` plus the files it installs. The app finds fixes from `MGVF-GAME`, `MGVF-SCOPE` and `MGVF-LOG` lines in the installers and from `process-features.json`, not from a list in code.
- Built DLLs are committed in `fixes/` next to their C source. Rebuild the DLL when its source changes; `check-builds.sh` catches a mismatch.
- `engine/` holds patches to CrossOver's Wine modules and the built modules for each CrossOver build (`engine/modules/<build>/`). After changing `engine/`, commit, then run `tools/export-engine-docs.py` and commit what it writes to `docs/engine/`.
- Installed apps take fixes, Wine modules and plugins from signed catalogs, separately from app releases.
