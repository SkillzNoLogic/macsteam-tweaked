# macSteam Tweaked

One macOS application combining macSteam, NotProton and MacGameFix beneath the SwiftUI shell in macsteam-ui. Fork credited to **Falhoo** and **SkillzNoLogic**.

Requires **Apple silicon and macOS 26+**. See [installation instructions](docs/INSTALL.md), [contributors](CONTRIBUTORS.md), and [upstream licenses and attribution](THIRD_PARTY.md).

## Features

- macSteam: install/uninstall, Steam repair, app imports, app configuration and settings.
- NotProton: runner setup/status, prefixes, backups and plugins.
- MacGameFix: Games, Improvements, Recomp, Game Feel, Game Report and Settings.

Views use existing component implementations in process. Unimplemented prototype Store, OnlineFix and Cloud Saves pages are excluded from release navigation.

## Updates and compatibility fixes

Version 1.1.1 fixes unified app page layout, launch and component wiring issues, aligns the NotProton source with the shipped 1.3.1 runtime, and shows component versions and upstream release checks under Updates. Sparkle updates use this repository's appcast and an Ed25519 key; updates are checked automatically, with installation presented to the user.

Install CrossOver downloads an official CodeWeavers trial archive, verifies its signature and Gatekeeper assessment, and installs into a chosen folder without overwriting an existing app. Activate normally with CodeWeavers. NotProton setup remains under Status.

Achievements refreshes cached schema lists using Falhoo's Definitive method. Install/reinstall the updated dylib and restart Steam to apply achievement, ticket, manifest, launch-option and library UI fixes. Optional cloud-error and Families compatibility switches are in macSteam Settings.

## Build

Install Xcode with Swift 6.2 or later, CMake, Git and authenticated GitHub CLI. Run:

```sh
./scripts/build-release.sh 1.1.1
```

This verifies pinned upstream runtime archives, builds the macSteam dylib and unified app, signs ad hoc, and creates a drag-to-Applications DMG plus SHA-256 checksum in dist/. Developer ID signing and notarization are not configured.

For incremental compilation after payload staging:

```sh
swift build --package-path macsteam-ui -c release
```

The root Package.swift exposes isolated component modules through Integration.swift adapters; macsteam-ui remains the executable. Component versions are independent of the combined app version. Keep upstream license notices when redistributing.

## Publishing updates

The Sparkle signing key is stored in the maintainer's macOS Keychain under account macsteam-tweaked. Never commit or upload the private key. After building, run python3 scripts/publish-appcast.py 1.1.1 --tag v1.1.1.

Publish both the DMG and update ZIP to that tag, then push appcast.xml. The script signs and verifies the archive before writing the feed. Subsequent releases must use the same key and a higher version. Unsigned CI builds are artifacts only, not update-feed publications.
