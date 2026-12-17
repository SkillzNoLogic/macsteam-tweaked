#!/bin/bash
# Opens every NotProton and MacGameFix page in a throwaway home and checks that each fits the window.
# Usage: scripts/ui-smoke-test.sh [MacSteam binary or .app] [folder for the pictures] [light|dark]
# The pictures need Screen Recording for the terminal; the checks do not.
set -euo pipefail
cd "$(dirname "$0")/.."
TARGET="${1:-$(swift build --package-path macsteam-ui -c release --show-bin-path)/MacSteam}"
OUT="${2:-$(mktemp -d)}"
LOOK="${3:-dark}"
HOME_DIR="$(mktemp -d)"
trap 'rm -rf "$HOME_DIR"' EXIT
mkdir -p "$OUT" "$HOME_DIR/Library/Application Support"
OUT="$(cd "$OUT" && pwd)"
VARS=(MACSTEAM_UI_SMOKE="$OUT" CFFIXED_USER_HOME="$HOME_DIR" HOME="$HOME_DIR" MACGAMEFIX_HOME="$HOME_DIR")
LOG="$OUT/smoke.log"
: > "$LOG"
if [ -d "$TARGET" ]; then
  # A bundle run straight from a shell opens no window, so LaunchServices starts it.
  ARGS=()
  for v in "${VARS[@]}"; do ARGS+=(--env "$v"); done
  open -n -W --stdout "$LOG" "${ARGS[@]}" "$TARGET" --args -appearance "$LOOK"
else
  env "${VARS[@]}" "$TARGET" -appearance "$LOOK" > "$LOG" || true
fi
cat "$LOG"
echo "pictures: $OUT"
# A crash leaves no PASSED line.
grep -qx PASSED "$LOG"
