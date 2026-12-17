#!/bin/bash
# Checks that NotProton and MacGameFix are each one version everywhere, and that the two work together.
# --online also compares them with the newest upstream releases.
set -euo pipefail
cd "$(dirname "$0")/.."
failed=0
check() { if [ "$2" = "$3" ]; then echo "ok    $1: $2"; else echo "FAIL  $1: $2, expected $3"; failed=1; fi; }
pin() { awk -v repo="$1" '$1 == "fetch" && $2 == repo { sub(/^v/, "", $3); print $3 }' scripts/build-release.sh; }
integrated() { awk '/#if MACSTEAM_INTEGRATED/ { on = 1 } on && /return "/ { split($0, a, "\""); print a[2]; exit }' "$1"; }
# Whether version $1 is $2 or later.
at_least() { [ "$(printf '%s\n%s\n' "$2" "$1" | sort -V | head -1)" = "$2" ]; }

NP="$(pin NotProtonNot/NotProton)"
MGF="$(pin MathiasKowoll/MacGameFix)"
check "NotProton source" "$(sed -n 's/^#define NOTPROTON_VERSION "\(.*\)"/\1/p' NotProton-main/dylib/version.h)" "$NP"
check "NotProton app version" "$(integrated NotProton-main/app/Sources/NotProtonApp/SystemStatus.swift)" "$NP"
check "MacGameFix app version" "$(integrated MacGameFix-main/app/Core.swift)" "$MGF"

# A source newer or older than the runtime files has switches the dylib does not read.
PAYLOAD=NotProton-main/app/Sources/NotProtonApp/Resources/payload
if [ -f "$PAYLOAD/run" ]; then
  if cmp -s "$PAYLOAD/run" NotProton-main/dylib/feats/compat_run.sh; then
    echo "ok    NotProton source and runtime files are the same release"
  else
    echo "FAIL  NotProton's source is not the release its runtime files came from"; failed=1
  fi
  for f in NotProton-main/signatures/macos.arm64/*.json; do
    cmp -s "$f" "$PAYLOAD/signatures/macos.arm64/$(basename "$f")" || { echo "FAIL  $(basename "$f") differs from the runtime files"; failed=1; }
  done
else
  echo "skip  no staged runtime files; run scripts/build-release.sh first"
fi

OLDEST="$(/usr/bin/plutil -extract oldest raw -o - MacGameFix-main/fixes/notproton-versions.json)"
if at_least "$NP" "$OLDEST"; then echo "ok    MacGameFix $MGF needs NotProton $OLDEST or later: $NP"
else echo "FAIL  MacGameFix $MGF needs NotProton $OLDEST or later, not $NP"; failed=1; fi

if [ "${1:-}" = --online ]; then
  for pair in "NotProtonNot/NotProton $NP" "MathiasKowoll/MacGameFix $MGF"; do
    set -- $pair
    check "newest $1" "$2" "$(gh api "repos/$1/releases/latest" --jq .tag_name | sed 's/^v//')"
  done
fi
exit $failed
