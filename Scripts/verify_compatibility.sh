#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
APP_DIR="${1:-$ROOT_DIR/dist/BoltZip.app}"
for name in "MacOS/BoltZipApp" "Helpers/boltzip" "Helpers/7zz" \
    "PlugIns/BoltZipFinderSync.appex/Contents/MacOS/BoltZipFinderSync" \
    "PlugIns/BoltZipDockTile.plugin/Contents/MacOS/BoltZipDockTile"; do
    binary="$APP_DIR/Contents/$name"
    for architecture in arm64 x86_64; do
        lipo "$binary" -verify_arch "$architecture"
        minimum="$(xcrun vtool -arch "$architecture" -show-build "$binary" | awk '/minos/ {print $2}')"
        if [ -z "$minimum" ]; then
            minimum="$(otool -arch "$architecture" -l "$binary" | awk '/LC_VERSION_MIN_MACOSX/ {found=1; next} found && /version/ {print $2; exit}')"
        fi
        if ! awk -v version="$minimum" 'BEGIN {split(version, parts, "."); exit !(version != "" && (parts[1] < 12 || (parts[1] == 12 && parts[2] == 0 && parts[3] == 0)))}'; then
            echo "FAIL: $name ($architecture) requires macOS $minimum" >&2
            exit 1
        fi
        if otool -arch "$architecture" -L "$binary" | grep -qE '/opt/homebrew/|/usr/local/'; then
            echo "FAIL: $name ($architecture) depends on a local third-party dylib" >&2
            exit 1
        fi
    done
done
for plist in "$APP_DIR/Contents/Info.plist" "$APP_DIR/Contents/PlugIns/BoltZipFinderSync.appex/Contents/Info.plist"; do
    test "$(plutil -extract LSMinimumSystemVersion raw "$plist")" = "12.0"
done
echo "COMPATIBILITY_ALL_OK (macOS 12+, arm64 + x86_64)"
