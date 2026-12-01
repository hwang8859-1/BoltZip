# AGENTS.md — Contributor & AI Agent Guide for BoltZip

Welcome! This file gives human contributors and AI coding agents an accurate map of **BoltZip**, its architecture, build/test workflows, and critical engineering invariants.

## 1. Project Overview

**BoltZip (`legacy/macos-12`, 0.9.4 candidate)** targets **macOS 12.0+**, with **Universal `arm64` + `x86_64`** executables, native Liquid Glass on macOS 26+ and native non-glass controls on older systems. This candidate backports the current 1.0.6 features and fixes; the latest published compatibility release remains 0.9.3. See `COMPATIBILITY_PARITY_20261201.md` for scope and validation. The core, CLI, Finder extension and desktop workflows match the high-version branch subject to the same documented archive-format limitations.

- **Repository**: `https://github.com/hwang8859-1/BoltZip.git`
- **Branch Governance (Option A — One `dev-X.Y.Z` branch per release)**:
  - **Active `dev-*` branch** (the GitHub **default branch**): All new feature work and contributor PRs must target this branch. Protected via repository ruleset against force-pushes and accidental deletion.
  - **Archived `dev-*` branches**: Every released `dev-X.Y.Z` branch is kept permanently as a **read-only archive**. No commits, pushes, force-pushes, merges, or deletions are allowed on it; fixes must go through the active `dev-*` branch and the next release.
  - **`main` (Protected Release Branch)**: Release-only. Direct pushes are blocked (`enforce_admins: true`); release merges require a PR from the same repository’s active `dev-*` branch or a designated `release/X.Y.Z-hotfix` branch using **Merge Commit** and passing `.github/workflows/pr-target-guard.yml`.
  - **`legacy/macos-12` (0.9.x compatibility)**: Intel / macOS 12+ fixes and explicitly authorized feature backports; retain Universal architecture, static dependencies and API fallbacks. Protected against force-pushes and deletion.
  - **Version Cutover**: After releasing `dev-X.Y.Z -> main` + tagging `vX.Y.Z`, run `./Scripts/cut_next_dev_branch.sh dev-X.Y.(Z+1)` (never pass `--cleanup-old`) to branch from `main` and advance GitHub's default branch, then immediately lock the previous `dev-X.Y.Z` branch with a ruleset (`Restrict updates` + `Restrict deletions`).
- **License**: MIT ([LICENSE](LICENSE))
- **Toolchain**: Swift 6.0+, Xcode / Command Line Tools with macOS 26+ / 27.2+ SDK, Universal (`arm64` + `x86_64`, minOS 12.0) static `zstd`, `xz` (`liblzma`), `lz4`, `libarchive` in `Vendor/Compression/` (regenerable via `Scripts/build_universal_deps.sh`).

---

## 2. Repository Map

```text
BoltZip/
├── Package.swift                        # SwiftPM manifest (CBoltCompression, BoltZipCore, boltzip, BoltZipApp, tests)
├── Scripts/
│   ├── build_app.sh                     # Release Universal (arm64 + x86_64, minOS 12.0) build -> dist/BoltZip.app + .dmg + BoltZipFinderSync.appex + codesign
│   ├── BundleResources/                 # App, Finder extension and Dock tile plist templates; Finder localizations
│   ├── verify_release.sh                # Verify bundle, DMG, checksums, packaged CLI and showcase
│   ├── e2e_finder_ui.sh                 # Exercise Finder URL actions against a packaged app
│   ├── create_dmg.sh                    # Creates drag-to-Applications HFS+ ULMO .dmg with Retina background & volume icon
│   ├── generate_dmg_bg.swift            # CoreGraphics Retina 1x/2x DMG drag-to-Applications backdrop generator
│   ├── build_universal_sevenzip.sh      # Rebuild the Universal 7-Zip helper from pinned upstream artifacts
│   ├── verify_compatibility.sh          # Check dual architectures, minOS and system dylibs for all components
│   ├── build_universal_deps.sh          # Compile Universal (arm64 + x86_64, minOS 12.0) static zstd/xz/lz4/libarchive into Vendor/Compression/
│   ├── generate_icon.swift              # App and document icon generator
│   └── IconResourceCompression.swift   # Lossless PNG recompression for document and Dock icons
├── Vendor/Compression/                  # Prebuilt Universal (arm64 + x86_64, minOS 12.0) headers & static libs (zstd, xz, lz4, libarchive)
├── Vendor/SevenZip/                     # Universal 7-Zip helper, SHA-256, source provenance and licenses
├── Sources/
│   ├── BoltZipDockTile/                 # Keeps the selected icon for the pinned Dock tile after quitting
│   ├── CBoltCompression/                # C wrapper statically linking zlib, libzstd, liblzma, libbz2, liblz4
│   │   ├── include/bolt_compression.h
│   │   ├── bolt_compression.c
│   │   └── bolt_libarchive.c            # Streaming bridge to the system libarchive
│   ├── BoltZipCore/                     # Platform-agnostic Swift archive engine (Sendable)
│   │   ├── Models/
│   │   │   ├── ArchiveModels.swift      # Formats, CompressionAlgorithm, EncryptionMethod, Entry, Options
│   │   │   ├── BoltZipError.swift
│   │   │   └── BoltZipVersion.swift     # Shared application, CLI and packaging version
│   │   ├── Codecs/
│   │   │   ├── CompressionCodec.swift   # Swift bridge over CBoltCompression + CRC32
│   │   │   ├── FilenameEncoding.swift   # Auto-detection for UTF-8, GB18030/GBK, Big5, Shift-JIS, EUC-KR, CP437
│   │   │   └── ZipCrypto.swift          # WinZip AE-2/AE-1 AES-256 (CommonCrypto/CryptoKit) + legacy ZipCrypto
│   │   ├── Formats/
│   │   │   ├── ZIP/                     # ZIP/ZIP64 reader, writer, volume I/O, binary structures and entry storage policy
│   │   │   ├── TarCodec.swift           # Pure Swift USTAR/PAX tar + .tar.{gz,zst,xz,bz2,lz4} + single-stream
│   │   │   ├── SevenZipVolumeDiscovery.swift # Split .7z.001+ volume discovery and StartHeader/NextHeader CRC validation
│   │   │   ├── SevenZipEditor.swift     # Non-split .7z staged in-place add/delete/rename/replace editor
│   │   │   ├── SevenZipWriter.swift       # Streaming libarchive 7z writer with byte progress and cancellation
│   │   │   ├── ArchiveFormatDetection.swift # Content-based read format detection, independent of filename
│   │   │   └── ExtendedArchiveDriver.swift # System libarchive reader for extended formats
│   │   ├── Engine/
│   │   │   ├── ArchiveAssociationService.swift # Shared LaunchServices UTI & default app association logic
│   │   │   ├── BoltArchiveEngine.swift  # Public archive interface and format dispatch for inspection, creation and editing
│   │   │   ├── ArchiveIntegrity.swift   # Integrity verification across formats
│   │   │   ├── ArchiveInputCollector.swift # Shared filesystem traversal & glob exclude matcher
│   │   │   ├── Extraction/              # Extraction orchestration, planning and output safety
│   │   │   ├── ZipRecovery.swift        # Damaged ZIP recovery with Local File Header fallback scan
│   │   │   └── BenchmarkRunner.swift    # Multi-codec local throughput & ratio benchmark
│   │   └── Icons/                       # Centralized AppIcon + 17 per-format Document Icon CG artwork & types
│   │       ├── BoltIconTypes.swift
│   │       ├── BoltIconArtwork.swift
│   │       ├── BoltAppIconArtwork.swift
│   │       └── BoltDocumentIconArtwork.swift
│   ├── BoltZipCLI/
│   │   ├── main.swift                   # `boltzip` entry point and command dispatch
│   │   ├── CLIArguments.swift           # Option parsing, resolution and defaults
│   │   ├── CLIOutput.swift              # Usage, JSON and terminal progress
│   │   └── *Command*.swift              # Archive operations, reports and system associations
│   ├── BoltZipFinderSync/
│   │   ├── FinderSync.swift             # Top-level Finder right-click "Bolt >" menu extension (sandboxed .appex)
│   │   └── FinderSync.entitlements
│   └── BoltZipApp/                      # Native macOS Liquid Glass desktop app
│       ├── App/                        # App entry, delegate, menu and boltzip:// routing
│       ├── Icons/                       # Cached AppKit bridge, SwiftUI icon views & entry file-icon resolver
│       │   ├── BoltIconRenderer.swift
│       │   ├── BoltBrandIconViews.swift
│       │   └── BoltFileIconCatalog.swift
│       ├── Localization/L10n.swift      # Idiomatic multi-language engine (Follow System / zh-Hans / zh-Hant / en / ja)
│       ├── Models/                    # Application preferences, appearance, updates and other shared state
│       ├── Workspace/                 # View model and workflow files for loading, navigation, preview, archive operations and Finder HUD
│       ├── Services/
│       │   ├── DropHelper.swift
│       │   ├── QuickActionInstaller.swift # pluginkit + lsregister manager for BoltZipFinderSync.appex
│       │   ├── QuickLookPreviewer.swift
│       │   ├── UpdateCheckerService.swift
│       │   └── WindowStyleConfigurator.swift # NSWindow translucency & background bridge
│       └── Views/                       # WelcomeDropZoneView, MainWindowView, CreateArchiveSheet, ActionSheets, GlassDesignSystem
├── Tests/BoltZipCoreTests/
│   └── BoltZipCoreTests.swift           # End-to-end XCTest suite
└── showcase/                            # Zero-dependency interactive landing page (index.html, styles.css, app.js)
```

---

## 3. Build, Test, and Packaging Commands

```bash
# Run full unit & interoperability test suite
swift test

# Build CLI and run real local codec benchmark
swift run -c release boltzip engines
swift run -c release boltzip bench

# Build the app bundle for local validation
./Scripts/build_app.sh --app-only --no-register

# Build release artifacts from a clean Git checkout
./Scripts/build_app.sh --no-register
codesign --verify --deep --strict dist/BoltZip.app
open dist/BoltZip.app
```

### Static Linking Note
`Package.swift` links system `libz`, `libbz2`, and `libiconv` alongside the Universal (`arm64` + `x86_64`, `minOS 12.0`) static archives in `Vendor/Compression/lib/lib{archive,zstd,lzma,lz4}.a` (with automatic fallback to `/opt/homebrew` or `/usr/local` if `Vendor/Compression` is absent) so `dist/BoltZip.app` and `boltzip` have **zero Homebrew runtime dylib dependencies**. Run `./Scripts/build_universal_deps.sh` to regenerate `Vendor/Compression` from SHA256-verified upstream sources.

---

## 4. Critical Engineering Invariants (Do Not Break)

1. **Swift 6 Strict Concurrency**: The project compiles in Swift 6 mode (`swift-tools-version: 6.0`, `.macOS(.v12)`). All UI state lives on `@MainActor` (`WorkspaceViewModel`, ObservableObject/Published for macOS 12), while heavy archive I/O runs inside `Task.detached` with `Sendable` models (`ArchiveEntry`, `ArchiveListing`, `CreateArchiveOptions`, `ExtractOptions`).
2. **WinZip AE-2 Specification (`ZipCrypto.swift`)**:
   - PBKDF2-HMAC-SHA1 (`1000` iterations) derives encryption key + auth key + 2-byte password verifier.
   - AES-256-CTR uses a **128-bit little-endian counter starting at `1`** (`[1, 0, ..., 0]`).
   - Authentication uses the first 10 bytes of `HMAC-SHA1(ciphertext)`. AE-2 sets header CRC32 to `0` (`skipCRC32 = true` only when `vendorVersion == 2`).
3. **Split-Volume Boundary Alignment (`ZipWriter.swift` / `ZipReader.swift`)**:
   - Always call `sink.ensureRoomBeforeHeader()` before capturing `localDisk` and `localOffset` for Local File Headers, Central Directory, and ZIP64 EOCD.
   - `ZipVolumeAccessor.readSpanning` handles payloads or headers spanning across `.z01`, `.z02`, ..., `.zip`.
4. **In-Place ZIP Editing (`ZipWriter.editArchive`)**:
   - Untouched entries are copied as raw compressed/encrypted payloads without recompression. Keep it zero-recompress!
   - Replacements retain the original entry position, codec, Store state and supported encryption mode. Unknown levels use disclosed codec defaults; unsupported modes must not silently change the source format.
   - ZIP containers including JAR/APK can be edited regardless of suffix. APK signing, SDK setup and installability validation are outside the basic editing workflow.
5. **Path Traversal Guard (`ArchiveExtractionDestination.safeDestinationURL`)**:
   - Never allow archive entries containing `..` or absolute paths to write outside the extraction root.
6. **FinderSync Extension Signing & IPC**:
   - `BoltZipFinderSync.appex` runs inside App Sandbox (`FinderSync.entitlements`).
   - In `build_app.sh`, sign `.appex` first **with `--entitlements`**, then sign the outer `BoltZip.app` **without `--deep`** so the extension's sandbox entitlements are not stripped.
   - Sign the embedded `BoltZipDockTile.plugin` before signing the outer app. The plug-in draws the pinned Dock tile in a system process using bundled icon images and the saved preference.
   - Finder menu clicks dispatch `boltzip://finder?op=...&path=...` URLs back to `BoltZipApp`, where the compatibility `WindowGroup` prefers and allows existing-window external events to prevent duplicate windows and `boltActivateAppToForeground` reliably orders the main window to the front.
7. **Portability & Localization**:
   - **Never** hardcode local user home paths (`/Users/<someone>/...`) in source code, scripts, or `showcase/`. Always resolve relative to `Bundle.main`, current working directory, or repository root.
   - Keep all user-facing UI strings inside `L10n.swift` across all supported languages (`zh-Hans`, `zh-Hant`, `en`, `ja`) with natural, platform-idiomatic phrasing (avoid literal machine-translated wording).

---

## 5. Verification Checklist Before Committing

1. `swift test` passes with 0 failures.
2. `./Scripts/build_app.sh --app-only --no-register` builds cleanly and `codesign --verify --deep --strict dist/BoltZip.app` passes. For release packaging, run `./Scripts/build_app.sh --no-register` from a clean Git checkout.
3. `plutil -lint dist/BoltZip.app/Contents/Info.plist dist/BoltZip.app/Contents/PlugIns/BoltZipFinderSync.appex/Contents/Info.plist` outputs `OK`.
4. Run `./Scripts/verify_compatibility.sh` to verify both architectures and deployment targets for the App, CLI, 7-Zip, Finder extension and Dock plug-in.
5. Check `git status` and `grep -rn "/Users/" Sources showcase Scripts` to ensure no personal paths or build artifacts leak into git.

## 6. Compatibility Development

Mainline release cutover commands run from the active dev checkout. The compatibility checkout uses its own 0.9.x candidate and release workflow.

- Do not copy the high-version Package.swift or ARM-only static libraries over this branch.
- New API availability belongs at the UI boundary; retain the macOS 12 WindowGroup, AppKit auxiliary windows, BoltLockedBox and ObservableObject notifications.
- The bundled 7-Zip must contain both architectures. Rebuild it with `Scripts/build_universal_sevenzip.sh`, verify its SHA-256, and preserve its license/source notices.
- App update candidates must be 0.9.x Universal DMGs. Classic AppIcon.icns must exist even when adaptive icon compilation succeeds.
- Runtime validation on macOS 12/13 and a physical Intel Mac remains a release-device check; a deployment-target build and Rosetta do not replace those devices.
