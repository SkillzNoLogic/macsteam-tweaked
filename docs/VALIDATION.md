# Release validation — 1.1.0

Validated on Apple silicon, Xcode 27.1 / Swift 6.4, December 17, 2026.

- Unified Swift release and updated native dylib builds: passed.
- License, family-interface, launch-options and manifest-response probes: passed.
- Cloud errors, shared-library rows and patch ordering: passed against Valve Steam build 1794536281; repeated patching, restoration and update recovery covered.
- Packaged --validate-bundle: passed.
- Bundle update feed URL, public key and version: verified.
- Ad hoc signature and DMG integrity: verified.

CrossOver download/install UI compiled; no 700 MB download or installation was performed on user data. Live achievements, Steam modification, game launch, controllers and recomp were not exercised. Visual inspection remains unavailable. End-to-end Sparkle replacement requires the next higher signed release. This release is a preview and is not notarized.
