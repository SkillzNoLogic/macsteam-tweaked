# macSteam Tweaked

<p align="center">
  <img src="docs/images/hero.svg" alt="macSteam Tweaked — Steam, unlocked and perfected on Apple silicon" width="100%">
</p>

<p align="center">
  <a href="https://github.com/SkillzNoLogic/macsteam-tweaked/releases/latest"><img src="docs/images/buttons/download.svg" alt="Download DMG"></a>
  <a href="docs/INSTALL.md"><img src="docs/images/buttons/install.svg" alt="Installation Guide"></a>
  <a href="https://github.com/SkillzNoLogic/macsteam-tweaked/releases"><img src="docs/images/buttons/releases.svg" alt="Releases"></a>
  <a href="https://github.com/SkillzNoLogic/macsteam-tweaked/issues/new"><img src="docs/images/buttons/issues.svg" alt="Report an Issue"></a>
</p>

<p align="center">
  <img alt="Release" src="https://img.shields.io/github/v/release/SkillzNoLogic/macsteam-tweaked?style=for-the-badge&amp;label=release&amp;labelColor=0F172A&amp;color=2563EB">
  <img alt="macOS 26+" src="https://img.shields.io/badge/macOS-26%2B-0EA5E9?style=for-the-badge&amp;labelColor=0F172A">
  <img alt="Apple silicon" src="https://img.shields.io/badge/Apple%20silicon-ARM64-10B981?style=for-the-badge&amp;labelColor=0F172A">
  <img alt="SwiftUI" src="https://img.shields.io/badge/SwiftUI-6-7C3AED?style=for-the-badge&amp;labelColor=0F172A">
  <img alt="License" src="https://img.shields.io/badge/License-AGPL--3.0-3B82F6?style=for-the-badge&amp;labelColor=0F172A">
  <img alt="Stars" src="https://img.shields.io/github/stars/SkillzNoLogic/macsteam-tweaked?style=for-the-badge&amp;labelColor=0F172A&amp;color=F59E0B">
</p>

<p align="center">
  <strong>One polished macOS companion for Steam — unlock, play, fix, sync and switch runners without leaving the app.</strong><br>
  macSteam · OnlineFix Manager · CloudRedirect · NotProton · Bridgeplay · MacGameFix<br>
  <sub>Fork of macSteam Tweaked, credited to <a href="https://github.com/Falhoo">Falhoo</a> and <a href="https://github.com/SkillzNoLogic">SkillzNoLogic</a>.</sub>
</p>

> [!IMPORTANT]
> Requires **Apple silicon** and **macOS 26 or later**. Steam itself is required for the injection, OnlineFix, CloudRedirect, NotProton and Bridgeplay workflows.

> [!WARNING]
> Release builds are **ad hoc signed and not Apple-notarized**. On first launch macOS may ask you to approve the app in **System Settings → Privacy & Security**. Only approve a download you trust.

---

## Contents

- [Highlights](#highlights)
- [Screenshots](#screenshots)
- [Feature Tour](#feature-tour)
- [Requirements](#requirements)
- [Installation](#installation)
- [Quick Start](#quick-start)
- [Usage Guide](#usage-guide)
- [Troubleshooting](#troubleshooting)
- [Building from Source](#building-from-source)
- [Publishing Updates](#publishing-updates)
- [Credits and License](#credits-and-license)

---

## Highlights

| Module | What it brings |
| --- | --- |
| **macSteam** | Steam injection, LuaTools and Hubcap storefronts, the LuaTools fix catalog, app imports, library management, achievement cache refresh, Cloud Saves and repair tools. |
| **OnlineFix Manager** | My Games and Add Games workflows, per-game OnlineFix patch routing, launch-option routing, seven-zip extraction and CloudRedirect integration. |
| **NotProton** | Steam Play on macOS through CrossOver, runner setup and status, prefixes, prefix backups, plugins and an official CrossOver installer. |
| **Bridgeplay** | A separate, free Wine-engine NotProton fork — verified download, first-run setup, one-click Steam switching and safe separation from NotProton’s files. |
| **MacGameFix** | Per-game fixes, NotProton plugin fixes, engine and Wine modules, dual-fan control, DualSense Game Feel, native Apple silicon recomps and privacy-friendly game reports. |
| **Unified shell** | A native SwiftUI sidebar, light and dark appearance, shared component state, signed Sparkle updates, component version checks and bundle validation. |

---

## Screenshots

<table>
  <tr>
    <td width="50%" align="center">
      <img src="docs/images/screenshots/install.png" alt="Install page" width="100%">
      <br><sub><strong>Install</strong> — deploy the macSteam runtime into Steam</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/images/screenshots/bridgeplay.png" alt="Bridgeplay page" width="100%">
      <br><sub><strong>Bridgeplay</strong> — verified install and runner switching</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <img src="docs/images/screenshots/fixes.png" alt="Fixes catalog" width="100%">
      <br><sub><strong>Fixes</strong> — search and install LuaTools game fixes</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/images/screenshots/cloud-saves.png" alt="Cloud Saves page" width="100%">
      <br><sub><strong>Cloud Saves</strong> — CloudRedirect for unlocked games</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <img src="docs/images/screenshots/plugins.png" alt="NotProton plugins page" width="100%">
      <br><sub><strong>NotProton Plugins</strong> — engine fixes, controllers and game rows</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/images/screenshots/recomp.png" alt="MacGameFix Recomp page" width="100%">
      <br><sub><strong>Recomp</strong> — native Apple silicon game ports</sub>
    </td>
  </tr>
</table>

<details>
<summary><strong>More screens</strong> — Settings, CrossOver, OnlineFix games hub and Updates</summary>
<br>
<table>
  <tr>
    <td width="50%" align="center">
      <img src="docs/images/screenshots/settings.png" alt="macSteam Settings" width="100%">
      <br><sub><strong>Settings</strong> — Lua source, cloud errors and families compatibility</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/images/screenshots/cross-over.png" alt="Install CrossOver page" width="100%">
      <br><sub><strong>Install CrossOver</strong> — official CodeWeavers trial download</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <img src="docs/images/screenshots/my-games.png" alt="OnlineFix My Games" width="100%">
      <br><sub><strong>OnlineFix My Games</strong> — games routed on launch</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/images/screenshots/updates.png" alt="Updates page" width="100%">
      <br><sub><strong>Updates</strong> — signed app updates and component versions</sub>
    </td>
  </tr>
</table>
</details>

---

## Feature Tour

All component views run **in process** inside the unified SwiftUI shell. Each project keeps its own version, implementation and license, while the sidebar brings every page together.

### macSteam

| Area | Capabilities |
| --- | --- |
| **Install & repair** | Installs or reinstalls `macsteam.dylib` and its runtime into Steam, offers a Steam client update block, opens Steam, uninstalls cleanly, repairs Steam and restores the client bridge after Steam updates. |
| **Store** | Browse **LuaTools** and **Hubcap** catalogs in one place. Search by game name or App ID, sign in to LuaTools with Discord, use a Hubcap access key, load the Hubcap library in pages of 100, and install Lua manifests directly. Game rows can also install MacGameFix fixes and recomps inline. |
| **Fixes** | Search the LuaTools fix catalog by game name or App ID. Filter by tag, **My games**, or native macOS support. Inspect fixes, install or reinstall, detect drift, install manifests, undo one fix or all fixes, copy an App ID and open the game on lua.tools. |
| **Apps / Games hub** | A single Games page with **Library**, **OnlineFix**, **Add** and **Fixes** tabs. Library shows unlocked games and nested DLC with selection, keyboard navigation, context menus, row-size control, removal and **Properties** tabs for LuaTools Fixes, OnlineFix and NotProton compatibility. |
| **Import Apps** | Drag and drop `.zip` archives, folders or `.lua` files, or choose them from disk. Review what will be imported, see why an item cannot be imported, remove entries, clear the queue and remember the preferred row size. |
| **Achievements** | Refresh the cached achievement schema for a Steam App ID. The dylib discovers schemas through Steam’s reviews API, writes per-account caches, sanitizes stats responses and keeps cached progress separate from discovery. |
| **Cloud Saves** | Install, update or remove CloudRedirect’s runtime in Steam, choose **Local storage**, **Custom folder**, **Google Drive**, **OneDrive**, **Cloudflare R2** or **S3-compatible** storage, and open CloudRedirect’s own window for provider sign-in, games, backups and migration. |
| **Settings** | Choose the Lua source (LuaTools or Hubcap), sign in or out of LuaTools, hide the What’s New shelf, hide Steam Cloud errors, treat family-shared games as owned, and manage app and component updates. |
| **Core fixes** | Ownership and license injection, ticket handling, manifest delivery, launch-option repair, achievement schema and cache handling, library UI fixes, shared-library/cloud fixes, Families compatibility and automated recovery after Steam replaces its bundle. |

> [!TIP]
> After installing or updating the dylib, restart Steam. If Steam updated itself and the bundle looks clean, **Repair Steam** or **Install → Reinstall** puts macSteam back.

### OnlineFix Manager

OnlineFix Manager lives inside the Games hub through the **OnlineFix** and **Add** tabs, with per-game actions available from **Apps → Properties → OnlineFix**.

| Area | Capabilities |
| --- | --- |
| **My Games** | Shows every game OnlineFix routes on launch, with artwork, App ID, applied patches and warnings. Open per-game **Patches** or remove a game from routing. |
| **Add Games** | Search Steam by name, add a game by Steam App ID with an optional name, or import a game from a file. Games do not need to be installed to be added. |
| **Patch routing** | Per-game patch controls for Steam launch routing and OnlineFix game packages, powered by the bundled `onlinefix.dylib`, compatibility profiles, `7zz` extraction and the OnlineFix routing bridge. |
| **Launch routing** | OnlineFix routing entries are merged into macSteam’s live configuration, and launch-option assignments are kept in sync with Steam. |
| **Steam integration** | The **OnlineFix…** hand-off appears on app rows and in Properties, opening the manager focused on that game. |

### NotProton

| Area | Capabilities |
| --- | --- |
| **Status** | Shows overall readiness, Steam location, NotProton version, CrossOver installations with build, version and runner/templates sizes, component status and maintenance actions. Block Steam client updates, reset Steam’s controller permission, add or remove CrossOver installs, repair Steam or remove everything. |
| **Install CrossOver** | Downloads the official CodeWeavers trial archive (about 700 MB), verifies its signature and Gatekeeper assessment, installs it into a chosen folder without overwriting an existing app, and opens CrossOver for normal activation. |
| **Prefixes** | Lists per-game Wine prefixes with game, tool, App ID, library and private size. Sort, back up a prefix or reveal it in Finder. |
| **Prefix Backups** | Lists backups with game, creation date and size. Reveal, delete one or delete all backups. |
| **Plugins** | Shows installed NotProton plugins by file, affected games and status, so engine fixes, controller patches, shader rows and MacGameFix rows can be managed in one place. |
| **Steam Play engine** | Enables Steam Play on macOS through CrossOver, with Rosetta and FEX tool variants, `lsteamclient` and `steam-shim` support, and runner patching kept inside NotProton’s support folder. |

### Bridgeplay

[Bridgeplay](https://github.com/raymondchins/Bridgeplay) is a separate NotProton fork by Raymond Chin that brings its own free Wine engine, so no CrossOver license is needed.

| Area | Capabilities |
| --- | --- |
| **Verified install** | Downloads the official Bridgeplay release, checks its SHA-256 or falls back to Bridgeplay’s Sparkle-signed appcast when GitHub is rate-limited, verifies its bundle identifier, team, Developer ID and notarization, and installs it to Applications. |
| **First-run safety** | Keeps Bridgeplay and NotProton files apart with the `.migrated-3.0.0` marker, and clears foreign injected libraries before Bridgeplay’s first setup so its installer accepts Steam. |
| **Steam switching** | Detects whether Steam is using Bridgeplay, NotProton or neither. Switching quits Steam, clears the current injection, installs the chosen engine into Steam and restores the previous injection if the switch fails. |
| **Compatibility** | Bridgeplay and NotProton share a game’s prefix, so a game may ask to rebuild it after a switch. NotProton and MacGameFix plugin fixes load only with NotProton. |

### MacGameFix

| Area | Capabilities |
| --- | --- |
| **Games** | Finds supported games in Steam libraries, CrossOver bottles and custom folders. Shows each game’s required graphics backend, CrossOver/D3DMetal version and fix status. Install or remove selected fixes, search, filter to **Needs you**, read special instructions, report whether a fix works, and use row menus for hand installation, diagnostics and per-game options. |
| **Fixes that stay fixed** | A background menu bar agent puts a fix back after Steam updates or verifies a game. Fixes and Wine modules arrive through signed catalogs without requiring a new app build. |
| **Improvements** | Installs NotProton plugins, engine fixes for Rosetta copy protection and CPU compatibility, Wine modules for CrossOver installs and runners, DualSense controller support, footer/fan helpers, compiled shader cache options, per-game general rows and program/mod runners inside a game’s prefix. |
| **Fans at full speed** | On Macs with fans, optionally installs a privileged helper that runs the fans at maximum while a NotProton game or recomp is running and hands them back to macOS afterwards. Can be disabled per game. |
| **Per-game rows** | Processors the game sees, frame-rate cap, ray tracing off, NVIDIA driver version, Metal HUD and speed options, shader-cache controls, fan overrides and more — installed into NotProton’s plugin rows. |
| **Recomp** | Runs supported games as native Apple silicon apps built from the copy you own: Batman: Arkham Asylum, BioShock Infinite, DOOM (2016), DOOM Eternal, Wolfenstein: The New Order, The Old Blood, II: The New Colossus, Youngblood, Ori and the Will of the Wisps, and Ori and the Blind Forest: Definitive Edition. Downloads the latest installer with size and SHA-256 checks, builds, updates and can add supported ports to Steam. |
| **Game Feel** | Turns a DualSense or DualSense Edge into a PS5-style controller: haptics over cable and Bluetooth, adaptive trigger effects, XInput vibration, Bluetooth-as-cable mode, full motor power, Edge-as-Edge handling and DualShock 4 mode. Configure every game or individual games, test effects and export settings. |
| **Game Report** | Inspects a game folder without changing it, guides you through symptoms and pre-report checks, and writes a privacy-minded report naming only that game — home folder as `~`, Mac name omitted — ready to attach to a GitHub issue. |
| **Settings** | Menu bar agent, controller battery display, icon choice, automatic MacGameFix/catalog/Wine-module updates, testing-fix visibility and background options. |

### Unified shell and distribution

| Feature | Details |
| --- | --- |
| **Native sidebar** | Library, macSteam, NotProton and MacGameFix groups in a frosted, Liquid Glass-style window with a light/dark appearance switch. |
| **Shared state** | Component models stay alive across page switches, so scans, installs and backups keep running while you navigate. |
| **Updates** | The app checks this repository’s Sparkle feed and verifies updates with an Ed25519 key. The Updates page also shows the pinned NotProton and MacGameFix component versions and links to their releases. |
| **Validation** | `--validate-bundle` checks the staged dylibs, OnlineFix payload, CloudRedirect runtime, signatures, catalogs and Hubcap store script. |
| **Background helpers** | The executable preserves helper modes such as `--hubcap-store-bridge`, `--onlinefix-sync`, `--install-cloud-redirect` and `--mgf-agent` for component background work. |

---

## Requirements

| | Requirement |
| --- | --- |
| **Mac** | Apple silicon (arm64) |
| **macOS** | macOS 26 or later |
| **Steam** | A Steam installation at `/Applications/Steam.app` |
| **Optional** | CrossOver 26.3 or a supported CrossOver Preview for NotProton; Bridgeplay for a free Wine engine |
| **Building** | Xcode with Swift 6.2+, CMake, Git and an authenticated GitHub CLI |

---

## Installation

1. Download **macSteam-Tweaked-1.2.2-arm64.dmg** from the [latest release](https://github.com/SkillzNoLogic/macsteam-tweaked/releases/latest).
2. Open the DMG and drag **macSteam Tweaked.app** to **Applications**.
3. Eject the disk image, then launch the app from Applications. Do not run installation tasks from the mounted DMG.
4. If macOS blocks the ad hoc-signed build, approve it in **System Settings → Privacy & Security**.
5. Continue with the [Quick Start](#quick-start) to inject macSteam into Steam and set up your runner.

More detail is in [docs/INSTALL.md](docs/INSTALL.md). Upstream attribution and licenses are in [THIRD_PARTY.md](THIRD_PARTY.md).

---

## Quick Start

1. **Open the Install page** in the sidebar and click **Install** or **Reinstall**.
2. Allow the macOS permission prompt so macSteam can modify Steam, let it restart Steam, then open Steam if needed.
3. **Configure your Lua source** in **Settings**: choose **LuaTools** and sign in with Discord, or choose **Hubcap** and connect an access key.
4. **Add games** from the **Store**, or use **Apps → Add** to search Steam, enter an App ID or import a `.lua`/`.zip`/folder. Install fixes from **Fixes** or **Apps → Properties**.
5. **Choose a runner**:
   - For CrossOver, use **Install CrossOver** or add an existing install in **NotProton → Status**, then activate CrossOver normally.
   - For a free engine, install and open **Bridgeplay** from its page and complete its Setup Assistant.
6. **Install game fixes** from **MacGameFix → Games** and, for NotProton games, install the plugins/modules from **Improvements**. Quit the game before changing its fix.
7. **Restart Steam** after installing or updating the dylib so the injected libraries reload.

---

## Usage Guide

### 1. First launch and Steam injection

1. Launch **macSteam Tweaked.app**.
2. Select **Install** under macSteam.
3. Click **Install** (or **Reinstall** when updating). macSteam copies its dylib, CloudRedirect runtime, OnlineFix support, signatures and profiles into Steam, updates Steam’s environment and restarts Steam.
4. Approve the system prompt if macOS asks for permission to modify Steam. If Steam was quit, press **Open Steam** or open Steam yourself.
5. Use **Allow Updates** / the update-block control to decide whether Steam may update its own client. A Steam client update replaces the injected bundle; macSteam normally repairs it automatically, or you can return to **Install → Reinstall**.
6. Use **Repair Steam** if the client is in a broken or unexpected state, and **Uninstall** to remove macSteam’s injected files.

> [!NOTE]
> **Updates** and **Settings** show the app version, NotProton and MacGameFix versions, and their upstream release links. Component versions are pinned together in each app build and are independent from the app version.

### 2. Adding games with the Store, Apps and Fixes

- **Store** — browse the selected Lua source:
  - **LuaTools**: search Steam by name or App ID and add a game within the daily quota.
  - **Hubcap**: connect with an access key, search or reload the catalog, load 100 more games at a time, and install a game’s Lua manifest directly.
- **Apps → Library** — manage unlocked games and nested DLC. Select rows, use **Properties…** for LuaTools Fixes, OnlineFix or NotProton compatibility, open OnlineFix for a game, or remove titles from the unlock list.
- **Apps → Add** — search Steam by name, add by App ID with an optional name, or choose **Import a file…** for a `.zip`, folder or `.lua` archive.
- **Import Apps** — the dedicated drag-and-drop import flow with review, validation and removable queue entries.
- **Fixes** — search the LuaTools fix catalog by name or App ID, filter by tag, **My games** or native macOS support, then install, reinstall, install a manifest or undo fixes. Drift is flagged when a game update changes files after a fix was applied.
- **Apps → Properties** — the quickest place to install or test a game’s OnlineFix package or manage its LuaTools fixes without leaving the game row.

> [!TIP]
> Use **Settings → General → Hide Steam Cloud errors** if you only want to silence Steam Cloud warning UI for unlocked games. To actually sync saves, configure **Cloud Saves** instead.

### 3. OnlineFix Manager

1. Open **Apps** and choose the **OnlineFix** tab to see **My Games** — every game OnlineFix routes on launch.
2. Select **Add** to search Steam or enter an App ID manually. A game does not need to be installed to be added.
3. Use the per-game **Patches** controls to choose which OnlineFix routing patches apply.
4. Open **Properties → OnlineFix** for a game to install its OnlineFix package, test the fix, cancel a test or uninstall it.
5. Use **Apps → OnlineFix** whenever you want to remove a game from routing.

Routing alone does not replace a Steamworks game’s own API pieces. For Steamworks online play, use **Apply Fix / Install** in the game’s OnlineFix properties so the game-side package is installed as well.

### 4. CrossOver and NotProton

1. In **Install CrossOver**, click **Download and Install…**. The app downloads the official CodeWeavers trial, verifies it and installs it to your chosen folder without replacing an existing CrossOver copy.
2. Open CrossOver once to finish its setup and activation.
3. In **NotProton → Status**, confirm Steam and NotProton are detected, review the CrossOver entry and use **Add CrossOver…** to register another installation if needed.
4. In Steam, right-click a game and open **Properties → Compatibility**. Enable **Force the use of a specific Steam Play compatibility tool** and choose the desired CrossOver/NotProton tool. If a game has both native macOS and Windows versions, forcing the tool makes Steam download and run the Windows build.
5. Use **Prefixes** to inspect or back up a game’s Wine prefix. Use **Prefix Backups** to restore space by deleting old backups.
6. Use **Plugins** to review installed engine fixes, controller patches, shader rows and MacGameFix rows.
7. Select **Status → Repair Steam** or **Remove Everything** only when you want to restore Steam and clean up NotProton’s integration.

### 5. Bridgeplay and switching Steam engines

1. Open **Bridgeplay** under NotProton.
2. Click **Download and Install** and wait for verification and installation to Applications.
3. Click **Open Bridgeplay** and follow its Setup Assistant. It downloads about 610 MB, sets up Rosetta and Apple’s graphics, and installs itself into Steam.
4. Return to the Bridgeplay page. **Steam is using** shows whether the current injection is Bridgeplay, NotProton or neither.
5. To switch, click **Switch Steam to Bridgeplay…** or **Switch Steam to NotProton…** and confirm. The app quits Steam, clears the old injection list so the installer accepts Steam, installs the chosen engine, and restores the previous list if the switch fails.
6. Start Steam again. If a game still launches with the other tool, choose the desired tool for that game in **Steam → Properties → Compatibility**.

> [!IMPORTANT]
> Both engines replace the libraries Steam loads. After switching between Bridgeplay and NotProton, other injected libraries such as macSteam, CloudRedirect or OnlineFix must be installed again from **Install** if you want them active alongside the engine. Bridgeplay and NotProton share game prefixes, so games may ask to rebuild a prefix after a switch. NotProton and MacGameFix plugin fixes work only with NotProton.

### 6. MacGameFix workflow

1. Open **MacGameFix → Games**. Add any extra library folder if needed, then press **Scan**.
2. Select a supported game and click **Install** or **Install Selected**. Quit the game first.
3. Read the game’s **Special Instructions…** if it has any — some games need launch options or a specific graphics backend in Steam.
4. If a game is already on the **CrossOver** side, use its row menu to switch it between CrossOver and NotProton.
5. Open **Improvements** to install NotProton plugins, engine fixes, Wine modules, DualSense support or optional extras such as fans at full speed. Close Steam and NotProton before installing plugins.
6. Use **Game Feel** to set DualSense haptics, triggers and vibration globally or per game.
7. Use **Recomp** to build or install supported native Apple silicon ports from your Windows copy of the game. Installers download what they need; supported ports can be added to Steam as shortcuts.
8. If a game does not work, open **Game Report**, choose the game, follow the pre-report checks and save the report or open a prefilled GitHub issue.

> [!TIP]
> For Unreal Engine games that show a black screen where videos should be, install MacGameFix’s **Unreal Engine videos** fix and, when instructed, add `NOTPROTON_UNREAL_VIDEO=1 %command%` to the game’s Steam launch options. The fix patches `winegstreamer.dll` for the game session.

### 7. Cloud saves

1. Open **Cloud Saves** and click **Install in Steam** or **Update** under **Runtime**.
2. Choose a provider: **Local storage**, **Custom folder**, **Google Drive**, **OneDrive**, **Cloudflare R2** or **S3-compatible**.
3. Click the provider setup button to choose a folder or open CloudRedirect’s own window and sign in with your account or bucket credentials.
4. Use CloudRedirect’s window for per-game cloud state, backups and migration. The Cloud Saves page is the quick control for the runtime and active provider.

> [!WARNING]
> CloudRedirect is experimental save-sync software. Back up saves you care about before enabling cloud sync for a game.

### 8. Updates and maintenance

- **Updates** checks the app’s signed Sparkle feed and shows the installed NotProton and MacGameFix component versions with links to their upstream releases.
- **MacSteam → Install → Reinstall** re-deploys the current dylib and runtime after an app update or a Steam client replacement.
- **Repair Steam** restores Steam to its original state; **Remove Everything** in NotProton removes both NotProton and its Steam integration.
- **MacGameFix** installs and updates fixes from signed catalogs, so game fixes and Wine modules can arrive without a new app release.

---

## Troubleshooting

| Symptom | What to try |
| --- | --- |
| **Steam crashed or won’t launch after an update** | Open **Install** and click **Reinstall**, then start Steam. The app also tries to repair a replaced Steam bundle automatically. |
| **Game launches with the wrong runner after switching** | In Steam, open **Properties → Compatibility**, force the compatibility tool and choose the Bridgeplay/CrossOver/NotProton tool. Check the **Bridgeplay** page for which engine is installed. |
| **Black screen or missing video in a game** | Quit the game, install its fix in **MacGameFix → Games**, check **Special Instructions**, and install NotProton plugins from **Improvements** if the fix requires them. |
| **MacGameFix fix says “Works only with NotProton”** | Install NotProton as the Steam runner; Bridgeplay does not load NotProton/MacGameFix plugin fixes. |
| **Online play does not connect** | Open the game’s **Properties → OnlineFix**, install the game-side OnlineFix package, and make sure the game is listed under **Apps → OnlineFix**. |
| **Cloud saves are not syncing** | Make sure the CloudRedirect runtime is installed in **Cloud Saves**, choose and set up a provider, then configure the game inside CloudRedirect’s window. |
| **Prompts about modifying Steam or other apps** | Allow macSteam in **System Settings → Privacy & Security → App Management** and approve the permission dialog. |
| **App cannot be opened after download** | Approve it under **Privacy & Security**. Current releases are ad hoc signed, not notarized. |
| **CrossOver not found** | Install it from **Install CrossOver**, open it once to activate, then add or refresh it in **NotProton → Status**. |

---

## Building from Source

Install **Xcode with Swift 6.2 or later**, **CMake**, **Git** and an authenticated **GitHub CLI**, then run:

```sh
./scripts/build-release.sh 1.2.2
```

The release script:

- verifies pinned upstream NotProton and MacGameFix archives,
- builds the macSteam, OnlineFix and CloudRedirect dylibs from source,
- stages signatures, profiles, catalogs, Hubcap store script and runtime payload,
- builds the unified SwiftUI app and signs it ad hoc,
- creates a drag-to-Applications DMG, update ZIP and SHA-256 checksum in `dist/`.

Developer ID signing and notarization are not configured.

For incremental compilation after payload staging:

```sh
swift build --package-path macsteam-ui -c release
```

Useful checks:

```sh
./scripts/check-components.sh
make -C macsteam-main test
"dist/macSteam Tweaked.app/Contents/MacOS/MacSteam" --validate-bundle
./scripts/ui-smoke-test.sh "dist/macSteam Tweaked.app"
```

The root `Package.swift` exposes isolated component modules through `Integration.swift` adapters; `macsteam-ui` remains the executable. Component versions are independent of the combined app version. Keep upstream license notices when redistributing.

---

## Publishing Updates

The Sparkle signing key is stored in the maintainer’s macOS Keychain under account `macsteam-tweaked`. Never commit or upload the private key.

After building:

```sh
python3 scripts/publish-appcast.py 1.2.2 --tag v1.2.2
```

Publish both the **DMG** and the **update ZIP** to that release tag, then push `appcast.xml`. The script signs and verifies the archive before writing the feed. Subsequent releases must use the same key and a higher version. Unsigned CI builds are artifacts only, not update-feed publications.

---

## Credits and License

**macSteam Tweaked** is maintained by [SkillzNoLogic](https://github.com/SkillzNoLogic) with credit to [Falhoo](https://github.com/Falhoo) and all upstream authors.

| Upstream project | Link |
| --- | --- |
| macSteam | [crghofficial/macsteam](https://github.com/crghofficial/macsteam) |
| NotProton | [NotProtonNot/NotProton](https://github.com/NotProtonNot/NotProton) |
| MacGameFix | [MathiasKowoll/MacGameFix](https://github.com/MathiasKowoll/MacGameFix) |
| Bridgeplay | [raymondchins/Bridgeplay](https://github.com/raymondchins/Bridgeplay) |
| CloudRedirect | [crghofficial/cloudredirect](https://github.com/crghofficial/cloudredirect) |
| Sparkle | [sparkle-project/Sparkle](https://github.com/sparkle-project/Sparkle) |

This repository is distributed under the **GNU Affero General Public License v3.0**; bundled and upstream components retain their own licenses. See [LICENSE](LICENSE), [THIRD_PARTY.md](THIRD_PARTY.md) and each component’s `LICENSE` for details.

<p align="center">
  <sub>See <a href="CONTRIBUTORS.md">CONTRIBUTORS.md</a> · <a href="docs/VALIDATION.md">release validation</a> · <a href="THIRD_PARTY.md">third-party notices</a> · <a href="https://github.com/SkillzNoLogic/macsteam-tweaked/releases">all releases</a></sub>
</p>
