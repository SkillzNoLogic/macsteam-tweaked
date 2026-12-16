# macSteam Tweaked

One macOS application combining macSteam, NotProton and MacGameFix beneath the SwiftUI shell in macsteam-ui. Fork credited to **Falhoo** and **SkillzNoLogic**.

Requires **Apple silicon and macOS 26+**. See [installation instructions](docs/INSTALL.md), [contributors](CONTRIBUTORS.md), and [upstream licenses and attribution](THIRD_PARTY.md).

## Features

- macSteam: install/uninstall, Steam repair, app imports, app configuration and settings.
- NotProton: runner setup/status, prefixes, backups and plugins.
- MacGameFix: Games, Improvements, Recomp, Game Feel, Game Report and Settings.

Views use existing component implementations in process. Unimplemented prototype Store, OnlineFix and Cloud Saves pages are excluded from release navigation.

## Build

Install Xcode with Swift 6.2 or later, CMake, Git and authenticated GitHub CLI. Run:

```sh
./scripts/build-release.sh 1.0.0
```

This verifies pinned upstream runtime archives, builds the macSteam dylib and unified app, signs ad hoc, and creates a drag-to-Applications DMG plus SHA-256 checksum in dist/. Developer ID signing and notarization are not configured.

For incremental compilation after payload staging:

```sh
swift build --package-path macsteam-ui -c release
```

The root Package.swift exposes isolated component modules through Integration.swift adapters; macsteam-ui remains the executable. Component versions are independent of the combined app version. Keep upstream license notices when redistributing.
