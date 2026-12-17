# Release validation — 1.1.1

Validated on Apple silicon, Xcode 27.1 / Swift 6.4, December 17, 2026.

- Unified Swift release and updated native dylib builds: passed.
- Packaged --validate-bundle: passed.
- Component version and runtime alignment (NotProton 1.3.1, MacGameFix 2.1.1): passed.
- UI smoke test across all NotProton and MacGameFix pages at 920x680 and 1120x800: passed.
- Bundle update feed URL, public key and version: verified.
- Ad hoc signature and DMG integrity: verified.

CrossOver download/install UI compiled; no 700 MB download or installation was performed on user data. Live achievements, Steam modification, game launch, controllers and recomp were not exercised. Visual inspection remains unavailable. This release is not notarized.
