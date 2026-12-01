#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
OUT_DIR="$ROOT_DIR/Vendor/SevenZip"
VERSION="26.06"
RELEASE_URL="https://github.com/ip7z/7zip/releases/download/$VERSION"
MAC_SHA256="b6f17920b4240940461dac8ef4009891881ac44d2a5ead625ede2ec8472185dd"
SOURCE_SHA256="a4e374c8f864f51df48c2cfd0e1413ec3b2ea030deae852d6a655402ebb61ac4"
WORK_DIR="$(mktemp -d "${TMPDIR:-/tmp}/boltzip-sevenzip.XXXXXX")"
trap 'rm -rf "$WORK_DIR"' EXIT

fetch_verified() {
    local name="$1" expected="$2"
    curl --fail --location --retry 2 "$RELEASE_URL/$name" -o "$WORK_DIR/$name"
    echo "$expected  $WORK_DIR/$name" | shasum -a 256 --check
}

fetch_verified 7z2606-mac.tar.xz "$MAC_SHA256"
fetch_verified 7z2606-src.tar.xz "$SOURCE_SHA256"
mkdir "$WORK_DIR/mac" "$WORK_DIR/src"
tar -xf "$WORK_DIR/7z2606-mac.tar.xz" -C "$WORK_DIR/mac" 7zz License.txt
tar -xf "$WORK_DIR/7z2606-src.tar.xz" -C "$WORK_DIR/src"
lipo "$WORK_DIR/mac/7zz" -verify_arch arm64

# The upstream macOS artifact is ARM-only. Build Intel from the identical source release.
make -C "$WORK_DIR/src/CPP/7zip/Bundles/Alone2" \
    -f ../../cmpl_mac_x64.mak -j"$(sysctl -n hw.ncpu)" \
    'MY_ARCH=-arch x86_64 -mmacosx-version-min=12.0'

mkdir -p "$OUT_DIR"
lipo -create "$WORK_DIR/mac/7zz" \
    "$WORK_DIR/src/CPP/7zip/Bundles/Alone2/b/m_x64/7zz" -output "$OUT_DIR/7zz"
chmod 755 "$OUT_DIR/7zz"
cp "$WORK_DIR/mac/License.txt" "$OUT_DIR/License.txt"
(
    cd "$OUT_DIR"
    shasum -a 256 7zz > 7zz.sha256
)
lipo -info "$OUT_DIR/7zz"
