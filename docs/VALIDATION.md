# Release validation — 1.0.0

Validated on Apple silicon with Xcode 27.1 / Swift 6.4, December 16, 2026.

- Unified Swift release build: passed.
- macSteam native dylib build: passed.
- MacGameFix library folder checks: passed.
- Packaged executable --validate-bundle: passed; locates NotProton payload/bridge and combined app resources.
- Packaged MacGameFix --menu-report and --native-sources-report: passed.
- codesign --verify --deep --strict: passed (ad hoc signature).
- hdiutil verify: passed.

Visual review and screenshots were unavailable because Computer Use denied app access. Steam installation, runner deployment, game modification, live controller input and recomp builds have not been exercised against this machine's user data. This release should be treated as a preview until those workflows are validated. The DMG is not notarized.
