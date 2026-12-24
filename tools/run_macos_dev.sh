#!/bin/bash
# Builds and launches CyberCultivationDev.app via LaunchServices (`open`) so
# macOS TCC attributes Accessibility / Input Monitoring permissions directly to
# CyberCultivationDev.app (`com.lichen.cyberCultivation.debug`) instead of the
# parent terminal (e.g. iTerm2), then attaches Flutter for hot reload.
#
# Usage:
#   ./tools/run_macos_dev.sh [--no-build]

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
APP_PATH="$REPO_ROOT/build/macos/Build/Products/Debug/CyberCultivationDev.app"
SKIP_BUILD=false

for arg in "$@"; do
  case "$arg" in
    --no-build)
      SKIP_BUILD=true
      ;;
  esac
done

cd "$REPO_ROOT"

if [ "$SKIP_BUILD" = false ]; then
  flutter build macos --debug
fi

if [ ! -d "$APP_PATH" ]; then
  echo "Error: Debug app not found at $APP_PATH" >&2
  exit 1
fi

# Terminate any stale Debug instance before relaunching
pkill -f "CyberCultivationDev.app/Contents/MacOS/CyberCultivationDev" 2>/dev/null || true

# Launch through LaunchServices so TCC attributes permissions to CyberCultivationDev.app
LOG_FILE="$(mktemp -t cyber_cultivation_dev.XXXXXX.log)"
cleanup() {
  rm -f "$LOG_FILE"
}
trap cleanup EXIT

open -n \
  --env "CYBER_CULTIVATION_SAVE_DIR=$REPO_ROOT" \
  --stdout "$LOG_FILE" \
  --stderr "$LOG_FILE" \
  "$APP_PATH"

# Wait for the Dart VM Service URL printed by the Flutter engine
VM_URL=""
for _ in $(seq 1 50); do
  VM_URL="$(grep -Eo 'http://127\.0\.0\.1:[0-9]+/[^[:space:]]+' "$LOG_FILE" 2>/dev/null | head -n 1 || true)"
  if [ -n "$VM_URL" ]; then
    break
  fi
  sleep 0.2
done

if [ -z "$VM_URL" ]; then
  echo "Warning: Could not detect Dart VM Service URL; app is running without flutter attach." >&2
  cat "$LOG_FILE" >&2
  exit 1
fi

# Attach Flutter CLI for hot reload / hot restart / DevTools
flutter attach -d macos --debug-url="$VM_URL"
