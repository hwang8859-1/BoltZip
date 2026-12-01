<div align="center">

# BoltZip ⚡

**Lightning-fast archives. Liquid-clear macOS craft.**

[简体中文](README.md) | [繁體中文](README.zh-Hant.md) | **English** | [日本語](README.ja.md)

![macOS 12.0+](https://img.shields.io/badge/macOS-12.0%E2%80%9326%20(Universal)-0ea5e9?style=flat-square)
![Swift 6](https://img.shields.io/badge/Swift-6.0-6366f1?style=flat-square)
![Release v0.9.3](https://img.shields.io/badge/release-v0.9.3-facc15?style=flat-square)
![License MIT](https://img.shields.io/badge/license-MIT-34d399?style=flat-square)

</div>

---

**BoltZip v0.9.3** is the Universal compatibility release supporting **macOS 12 Monterey through macOS 26+ (Apple Silicon `arm64` & Intel `x86_64`)** (new development on `main` targets Apple Silicon + macOS 26+ exclusively). It pairs the productive, desktop-class archive workflows popularized by Windows tools (7-Zip, WinZip, Bandizip) with native macOS styling—enabling **Liquid Glass** on macOS 26+ while cleanly disabling glass effects on macOS 12–15—so you never have to extract an entire archive just to inspect or edit one file.

## Compatibility 0.9.4 candidate (unreleased)

This branch now includes the current 1.0.6 features and fixes while retaining macOS 12+ and Universal ARM/Intel support: encrypted and split 7z archives, non-split 7z editing, text editing and file replacement in ZIP/JAR/APK, damaged ZIP recovery, standalone Gzip/XZ, drag-out and nested archives, in-app updates, and the seven `boltzip mcp` tools. Extraction publication, source-volume protection, missing volumes, password retries, and CLI size overflow fixes are included.

0.9.3 remains the published compatibility release. Build a candidate with `./Scripts/build_app.sh --app-only --no-register`, then run `./Scripts/verify_compatibility.sh`. See the [parity and validation report](COMPATIBILITY_PARITY_20261201.md).


## ✨ Highlights

- **Auto-Remove `.DS_Store` & macOS Junk**: Automatically strips `.DS_Store`, `__MACOSX`, `._*`, `.Spotlight-V100`, and `.Trashes` during archive creation, in-place ZIP additions, and extraction—keeping archives clean for Windows/Linux recipients and preventing `__MACOSX` from breaking Smart Extract (opt out via `--keep-junk` in CLI or the toggle in UI).
- **Top-Level Finder Context Menu `Bolt ›`**: Powered by a sandboxed native `FinderSync` extension (`BoltZipFinderSync.appex`), quick actions appear directly at the top level of Finder’s right-click menu—never buried under Services:
  - Smart Extract / Extract to Subfolder / Browse in BoltZip / Verify Integrity
  - Instant Compress to `ZIP`, `TAR.ZST (Zstd)`, `7z`, or Encrypted & Split Archive Wizard
- **Browse & Edit Inside Archives**: Double-click or press `Space` to preview entries via macOS Quick Look without full extraction. Navigate folder trees, search/sort, inspect CRC32 & metadata, export selected entries into a new ZIP, and **add, rename, or delete inside ZIP files** with zero recompression of untouched entries.
- **Liquid Glass & Legacy macOS Fallback**:
  - On macOS 26+, toggle window translucency and fine-tune background opacity (`25% – 100%`) live; on macOS 12–15, glass effects are cleanly disabled in favor of crisp native controls;
  - Independently show/hide home modules (Finder setup banner, feature highlights, recent archives), sidebar summary, and status bar;
  - Shrinks cleanly down to a compact `336 × 232` mini drop window (keeping only the core drop zone at minimal height).
- **Idiomatic Multi-Language Support**: Automatically follows your macOS system language or switches live between **简体中文**, **繁體中文**, **English**, and **日本語**.
- **Pure Open-Source Universal Codec Core**: Statically links Universal (`arm64 + x86_64`) `zlib`, `libzstd`, `liblzma`, `libbz2`, `liblz4`, and `libarchive` (zero Homebrew runtime dylib dependencies, with full `.rar/.7z/.iso/.cab/.xar` support).
- **Cross-Platform Fidelity**:
  - **WinZip AE-2 AES-256** encryption (`PBKDF2-HMAC-SHA1` + `AES-256-CTR` + 10-byte `HMAC-SHA1`) and legacy `ZipCrypto`;
  - Automatic detection of `GB18030 / GBK`, `Big5`, `Shift-JIS`, and `EUC-KR` filenames in Windows-created ZIPs;
  - Supports `.z01/.z02/.../.zip` split volumes and Smart Extract (avoids nested duplicate folders).

## 🚀 Quick Start

```bash
git clone --branch legacy/macos-12 https://github.com/hwang8859-1/BoltZip.git
cd BoltZip

# 1. Run all unit & interoperability tests
swift test

# 2. Build BoltZip.app (includes FinderSync extension, CLI & release zip)
./Scripts/build_app.sh
open dist/BoltZip.app
```

### CLI Usage (`boltzip`)

```bash
swift run -c release boltzip engines
swift run -c release boltzip bench
swift run -c release boltzip a release.zip ./src --algo zstd --aes256 --password YourPassword
swift run -c release boltzip t release.zip --password YourPassword
swift run -c release boltzip x release.zip ./out --mode smart
```

## 🧩 Interactive Showcase & Developer Docs

- **Live Showcase & Download Page**: Visit [**https://122.51.112.183/boltzip/**](https://122.51.112.183/boltzip/) to explore the live interactive Windows-Zip UI simulator, multi-language switcher, codec benchmarks, and direct downloads for `BoltZip v0.9.3 Universal` & source archives (sources in [showcase/](showcase/)).
- **Contributor & AI Agent Guide**: See [AGENTS.md](AGENTS.md) for architecture boundaries, static-linking details, and engineering invariants.
- **Release History**: See [CHANGELOG.md](CHANGELOG.md).

## 📄 License

Released under the [MIT License](LICENSE).
