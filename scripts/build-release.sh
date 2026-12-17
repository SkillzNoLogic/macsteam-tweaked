#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
VERSION="${1:-1.2.2}"
CACHE="$PWD/.cache/upstream"
mkdir -p "$CACHE" dist
fetch() {
  local repo="$1" tag="$2" asset="$3" digest="$4"
  [ -f "$CACHE/$asset" ] || gh release download "$tag" --repo "$repo" --pattern "$asset" --dir "$CACHE"
  printf '%s  %s\n' "$digest" "$CACHE/$asset" | shasum -a 256 -c -
}
fetch NotProtonNot/NotProton v1.3.1 NotProton.zip b07813a4a9f354003c2ad76c82855fb4f08b025e8c71862f7392db32b790161e
fetch MathiasKowoll/MacGameFix v2.1.1 MacGameFix-2.1.1.zip d3212c4500e3dd13fb8ab50692c37a1997e2bf0bcdac4cc700c86f3290b8e5c4
ditto -x -k "$CACHE/NotProton.zip" "$CACHE/notproton"
ditto -x -k "$CACHE/MacGameFix-2.1.1.zip" "$CACHE/macgamefix"
NP="$CACHE/notproton/NotProton.app/Contents/Resources/NotProtonApp_NotProtonApp.bundle/Contents/Resources/payload"
ditto "$NP" NotProton-main/app/Sources/NotProtonApp/Resources/payload
make -C macsteam-main -j4
swift build --package-path macsteam-ui -c release
BIN="$(swift build --package-path macsteam-ui -c release --show-bin-path)"
APP="$PWD/dist/macSteam Tweaked.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" "$APP/Contents/Frameworks"
cp "$BIN/MacSteam" "$APP/Contents/MacOS/MacSteam"
for resource in "$BIN"/*.bundle; do [ ! -e "$resource" ] || ditto "$resource" "$APP/Contents/Resources/$(basename "$resource")"; done
FW="$(find macsteam-ui/.build -path '*/macos-arm64_x86_64/Sparkle.framework' -type d -print -quit)"
[ -n "$FW" ]
ditto "$FW" "$APP/Contents/Frameworks/Sparkle.framework"
install_name_tool -add_rpath @executable_path/../Frameworks "$APP/Contents/MacOS/MacSteam"
ditto "$CACHE/macgamefix/MacGameFix.app/Contents/Resources" "$APP/Contents/Resources"
cp macsteam-main/out/macsteam.dylib "$APP/Contents/Resources/"
printf '0.9.0-tweaked' > "$APP/Contents/Resources/macsteam.dylib.version"
ditto macsteam-main/signatures "$APP/Contents/Resources/signatures"
cp macsteam-main/macsteam-app/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
# OnlineFix Manager's resources (injected dylib, 7-Zip, Steam profiles, Photon chain).
./scripts/build-onlinefix.sh "$APP"
# CloudRedirect's native runtime (cloud_redirect.dylib, CLI and credential helpers).
./scripts/build-cloudredirect.sh "$APP"
mkdir -p "$APP/Contents/Resources/Licenses"
cp macsteam-main/LICENSE "$APP/Contents/Resources/Licenses/macsteam.txt"
cp NotProton-main/LICENSE "$APP/Contents/Resources/Licenses/NotProton.txt"
cp MacGameFix-main/LICENSE "$APP/Contents/Resources/Licenses/MacGameFix.txt"
cp CONTRIBUTORS.md THIRD_PARTY.md "$APP/Contents/Resources/"
NP_VERSION="$(awk '$1 == "fetch" && $2 == "NotProtonNot/NotProton" { sub(/^v/, "", $3); print $3 }' scripts/build-release.sh)"
MGF_VERSION="$(awk '$1 == "fetch" && $2 == "MathiasKowoll/MacGameFix" { sub(/^v/, "", $3); print $3 }' scripts/build-release.sh)"
python3 - "$APP" "$VERSION" "$NP_VERSION" "$MGF_VERSION" <<'PY'
import plistlib,sys
from pathlib import Path
app,version,np_version,mgf_version=sys.argv[1:]
info=dict(CFBundleName='macSteam Tweaked',CFBundleDisplayName='macSteam Tweaked',CFBundleIdentifier='io.github.skillznologic.macsteam-tweaked',CFBundleExecutable='MacSteam',CFBundlePackageType='APPL',CFBundleShortVersionString=version,CFBundleVersion=version,LSMinimumSystemVersion='26.0',CFBundleIconFile='AppIcon',NSPrincipalClass='NSApplication',NSHighResolutionCapable=True,NSHumanReadableCopyright='Fork by Falhoo and SkillzNoLogic; upstream authors credited in THIRD_PARTY.md',NotProtonVersion=np_version,MacGameFixVersion=mgf_version)
info.update(SUFeedURL='https://raw.githubusercontent.com/SkillzNoLogic/macsteam-tweaked/main/appcast.xml', SUPublicEDKey='QFrz70cSIHOQ8GKqmgkgK/q1OmimkIrxzuQBdUiOidI=', SUEnableAutomaticChecks=True, SUAutomaticallyUpdate=False)
with open(Path(app)/'Contents/Info.plist','wb') as f: plistlib.dump(info,f)
PY
codesign --force --deep --sign - "$APP"
codesign --verify --deep --strict "$APP"
ditto -c -k --sequesterRsrc --keepParent "$APP" "dist/macSteam-Tweaked-$VERSION-arm64.zip"
STAGE="$(mktemp -d "$PWD/.cache/dmg.XXXXXX")"
ditto "$APP" "$STAGE/macSteam Tweaked.app"
ln -s /Applications "$STAGE/Applications"
cp docs/INSTALL.md "$STAGE/INSTALL.txt"
hdiutil create -volname 'macSteam Tweaked' -srcfolder "$STAGE" -ov -format UDZO "dist/macSteam-Tweaked-$VERSION-arm64.dmg"
shasum -a 256 "dist/macSteam-Tweaked-$VERSION-arm64.dmg" > "dist/macSteam-Tweaked-$VERSION-arm64.dmg.sha256"
echo "Built dist/macSteam-Tweaked-$VERSION-arm64.dmg"
