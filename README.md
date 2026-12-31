<p align="center"><img src="Sources/Assets.xcassets/AppIcon.appiconset/icon_256.png" alt="Cruft icon" width="120" /></p>

<h1 align="center">Cruft</h1>

<p align="center"><strong>Make room for what matters.</strong></p>

<p align="center"><strong>English</strong> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a><br />
<a href="https://github.com/dofy/Cruft">GitHub</a> · <a href="https://github.com/dofy/Cruft/issues">Issues</a></p>

<p align="center">
  <img src="https://img.shields.io/badge/Mac-Apple%20Silicon-536b83?style=flat-square" alt="Mac: Apple Silicon" />
  <img src="https://img.shields.io/badge/macOS-14%2B-253a4a?style=flat-square" alt="macOS 14 or later" />
  <img src="https://img.shields.io/badge/UI-SwiftUI-e27650?style=flat-square" alt="SwiftUI" />
  <img src="https://img.shields.io/badge/cleanup-developer%20tools-607d75?style=flat-square" alt="Developer tool cleanup" />
  <img src="https://img.shields.io/badge/restore-history-8a7460?style=flat-square" alt="Restore history" />
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/clean-dark.png" />
    <source media="(prefers-color-scheme: light)" srcset="docs/images/clean-light.png" />
    <img src="docs/images/clean-light.png" alt="Cruft spatial mosaic cleanup canvas" width="900" />
  </picture>
</p>

[Cruft](https://cruft.phpz.org/) is a small native **macOS app** that clears the *cruft* a developer machine piles
up — Xcode DerivedData, toolchain caches (npm/pnpm/yarn, Cargo, Go, Gradle,
Maven, pip, SwiftPM), Docker caches, system caches, logs, Homebrew/CocoaPods/gem
leftovers, and the Trash — plus scanners for stale project build artifacts,
leftover installers, app leftovers, and background items. Spatial mosaic UI with
per-task size estimates, Safe/Deep presets, and recoverable Trash restore points.

## What it does

Six panes switched from a floating bottom dock (or `⌘1`–`⌘6`): **Clean**,
**Build products**, **Installers**, **App cleanup**, **Background apps**, and
**Restore history**.

### Clean pane

Pick exactly what to run directly on a proportional mosaic canvas, or switch
between the **Safe routine** (recoverable / auto-rebuilding targets only) and
**Deep clean** presets in the top bar. Tasks whose CLI tool is missing (`brew`,
`mas`, `pod`, `gem`, `pnpm`, `go`, `docker`) dim automatically; toolchain-cache
tiles only appear when that toolchain's cache directory actually exists.

#### Update — *off by default*

| Task | Runs |
|------|------|
| Homebrew | `brew update` + `upgrade` + `upgrade --cask --greedy` |
| App Store apps | `mas upgrade` |

#### Developer caches — *on by default (except Maven)*

| Task | Target |
|------|--------|
| npm | `~/.npm/_cacache` |
| pnpm | `pnpm store prune` |
| yarn | `~/Library/Caches/Yarn` |
| Cargo | `~/.cargo/registry/{cache,src}` |
| Go | `go clean -cache -modcache` (modcache is read-only, so cleaned via `go`) |
| Gradle | `~/.gradle/caches` |
| Maven | `~/.m2/repository` — *off by default* (full re-download is costly) |
| pip | `~/Library/Caches/pip` |
| SwiftPM | `~/Library/Caches/org.swift.swiftpm` |

#### Clean — *Safe routine by default*

| Task | Target |
|------|--------|
| CocoaPods cache | `pod cache clean --all` |
| Xcode | DerivedData, Archives, Products, unavailable simulators, old iOS DeviceSupport (keeps latest) — *manual opt-in; archives include release symbols* |
| System caches | `~/Library/Caches` |
| Application logs | `~/Library/Logs` |
| Trash | `~/.Trash` — *off in Safe routine* |
| Homebrew | `brew cleanup` |
| Ruby gems | `gem cleanup` |
| Docker | Build cache, dangling images; stopped containers and unmounted volumes *manual opt-in* |

Startup uses Safe routine. Updates, Maven, Trash, Xcode, stopped Docker containers and unmounted volumes start unchecked. Deep clean adds Maven and Trash, but Xcode, stopped containers and unmounted volumes still require individual selection. Container cleanup permanently removes writable-layer data; Xcode cleanup moves archives to Trash and permanently deletes unavailable simulators.

### Project artifacts pane

Scans `~/Works`, `~/Projects`, `~/Developer` (plus custom roots) for build/dependency directories
(`node_modules`, `.next`, `dist`, `build`, `target`, `.build`, `venv`, `.venv`,
`vendor`, `Pods`, `DerivedData`), plotting each on a 2D age-vs-size scatter
canvas alongside a sortable list. Projects touched within the last 7 days sit
inside a protection zone and start **unselected** to avoid nuking an active
tree. Selected items go to the **Trash** (recoverable), not a hard delete.

### Installers pane

Scans `~/Downloads` and `~/Desktop` for leftover `.dmg` / `.pkg` files and
displays them as a visual media deck. All start unselected — you confirm each.
Selected items go to the **Trash**.

### Applications pane

Scans `/Applications` and `~/Applications` in an inline two-column studio,
checking the selected app against known user-level Library locations. Exact
bundle-ID matches start selected; name-only matches are shown as
lower-confidence candidates and start unselected. The app bundle and confirmed
related files move to the Trash together.

Cruft does not install a privileged helper. Apps protected by administrator
ownership are reported as failures instead of triggering an elevated deletion.

### Background apps pane

Inspects macOS `sfltool dumpbtm` output across four summary metrics and three
swimlanes (**Login items**, **Background agents**, and **System daemons**),
flagging orphaned entries whose parent app is no longer installed.

### Recovery history

File-based cleanup, project artifacts, installers, and application cleanup save
the original and trashed paths in
`~/Library/Application Support/Cruft/deletion-history.json`, presented as a
restore vault with per-batch retention rings. A batch can be restored while its
files remain in the Trash. Existing files at the original path are never
overwritten.

Command-based jobs (`brew`, package-manager commands, `simctl`, Docker prune)
and emptying the Trash remain non-recoverable.

## Interface

- **Spatial mosaic canvas** — warm paper (Light) and warm slate (Dark) canvas
  with a 12-tone frosted acrylic palette, live disk horizon bar showing
  projected free space, and a floating bottom dock + context action capsule.
- **Size estimates & rescan** — each cleanable directory shows its current disk
  usage (deduplicating hard links), computed in the background on launch,
  re-estimated after a run, and refreshable anytime (`↻` or `⌘R`).
- **Safe / Deep presets** — toggle between daily recoverable cleanup and full
  deep cleanup from the top bar.
- **Per-task details** — an ⓘ button on every tile opens a popover listing the
  exact paths / commands that task touches.
- **Keyboard shortcuts** — `⌘1`–`⌘6` switch panes, `⌘R` refreshes or rescans,
  `⌘L` toggles the live run log drawer, `⌘F` focuses search, and `⌘Return`
  triggers the primary action.
- **Live run log drawer** — a slide-up console drawer (collapsed by default,
  auto-expands during a run) streams task output live.
- **Confirmation gate & operation log** — every cleanup run must be confirmed
  with recoverability details and is appended to
  `~/Library/Logs/Cruft/operations.log` (timestamp, freed bytes, tasks).
- **Central permission gate** — startup checks Full Disk Access without enumerating
  cleanup folders. Until access is granted, scanning and cleanup stay paused behind
  one in-app permission reminder.

## Localization

The UI ships in English, Simplified Chinese and Traditional Chinese, following
the system language. There is no in-app language picker — set it per app under
System Settings → General → Language & Region.

- Source language is `en`. Every `defaultValue` in the Swift code is English.
- Copy lives in `Sources/Localizable.xcstrings`; the Full Disk Access and folder
  usage descriptions live in `Sources/InfoPlist.xcstrings` (the English base
  comes from the `INFOPLIST_KEY_*` entries in `project.yml`).
- `./Scripts/check-localization.sh` (also a CI step) fails on a missing key, a
  missing translation, an orphaned catalog entry, or Chinese hardcoded in Swift.
- Enum raw values that double as `Identifiable.id` (`CleanupCategory`,
  `AppMatchConfidence`) are stable ASCII identifiers, never display text.
- `deletion-history.json` stores **keys** (`titleKey`, `taskKeys`) alongside the
  text, so a restore point written in one language still renders in whatever
  language you switch to. Records written before this change have no keys and
  fall back to the text they were saved with.
- `~/Library/Logs/Cruft/operations.log` is a diagnostic log and stays in a fixed
  English format regardless of UI language.

## Safety

- File-based Clean-pane deletions move to the Trash through Swift's
  `FileManager`; a single protected file is skipped instead of aborting the run.
- Scanner-pane deletions (project artifacts, installers) move to the **Trash**
  via `trashItem`, so they are recoverable until the Trash is emptied.
- Cleanup targets stay in user-owned locations (`~/Library/...`, `~/.Trash`,
  home-directory caches). The Applications pane may also move an explicitly
  selected app bundle from `/Applications`; it never scans or removes broad
  system directories such as `/Library` or `/System`.
- Cruft requests **Full Disk Access** because macOS protects app data, logs,
  Downloads, Desktop, and Trash separately. The permission is managed by macOS;
  Cruft does not scan those locations before the permission check succeeds.
- The app is **not sandboxed** — it needs to invoke `brew`/`mas`/`pod`/`gem`/
  `go`/`pnpm`/`xcrun` and delete cache files in your home directory.

## Build & Run

Requires Xcode 16+ and [xcodegen](https://github.com/yonaskolb/XcodeGen)
(`brew install xcodegen`). Regenerate the checked-in `.xcodeproj` after editing
`project.yml`.

```bash
xcodegen generate                # regenerate Cruft.xcodeproj
open Cruft.xcodeproj             # then Run (⌘R) in Xcode
```

Or from the command line:

```bash
xcodebuild -project Cruft.xcodeproj -scheme Cruft -configuration Release build
```

Tests and the localization gate:

```bash
xcodebuild test -project Cruft.xcodeproj -scheme Cruft \
  -destination 'platform=macOS' CODE_SIGNING_ALLOWED=NO
./Scripts/check-localization.sh
```

To install the build into `/Applications`:

```bash
./Scripts/install-local.sh
```

Use the script rather than copying the build yourself. `project.yml` signs
ad-hoc, and TCC can only pin an ad-hoc signature to the binary's cdhash, so a
Full Disk Access grant silently stops applying as soon as the app is rebuilt —
the toggle stays on and the app still reports no file access. The script signs
with a self-signed `Cruft Local Development` certificate (created in the login
keychain on first run), which TCC pins instead, so the grant survives rebuilds.

### Packaging a build for someone else

```bash
./Scripts/package-release.sh          # → dist/Cruft-<version>.dmg
```

The script builds Release as an Apple Silicon (`arm64`) binary, signs it, and writes a DMG containing
the app, an `Applications` symlink and a trilingual first-run note.

Cruft cannot ship on the Mac App Store: it is not sandboxed and it needs Full
Disk Access. That leaves a Developer ID signature with notarization, or a
self-signed one. By default the script signs with a self-signed `Cruft
Distribution` certificate, which means macOS blocks the app on first launch and
the recipient has to approve it once in System Settings > Privacy & Security —
the note inside the DMG walks them through it. Back that certificate up and sign
every later build with it, or macOS stops recognising the builds as the same app
and everyone has to grant Full Disk Access again.

With a paid Apple Developer account, pass the real identity instead and the
warning disappears:

```bash
SIGNING_IDENTITY="Developer ID Application: Name (TEAMID)" \
  ./Scripts/package-release.sh
```

That path also enables the hardened runtime and a secure timestamp, which
notarization requires. Notarization itself (`xcrun notarytool submit` and
`stapler staple`) is not yet wired up.

## Project layout

```
Sources/
├── CruftApp.swift          # @main App entry, window sizing, and keyboard shortcuts
├── ContentView.swift       # unified toolbar, disk horizon bar, floating dock, and action capsule
├── FeatureViews.swift      # mosaic clean, scatter projects, installers, app studio, BTM, and history panes
├── RowViews.swift          # mosaic tiles, compact chips, scan/app/BTM/history cards, and popovers
├── DesignSystem.swift      # 12-tone OKLCH frosted acrylic palette, surfaces, rings, and button styles
├── FolderAccess.swift      # Full Disk Access probe, reminder, and settings link
├── AppCleaner.swift        # installed-app and conservative related-file scanning
├── DeletionHistory.swift   # persistent recoverable batches and restore logic
├── CleanerViewModel.swift  # @MainActor state + run loop + history
├── CleanerEngine.swift     # maps each task to shell / file actions
├── Scanner.swift           # project-artifact + installer scanners, ScanViewModel
├── Shell.swift             # Process runner + FileManager cleaner + moveToTrash
├── Models.swift            # CleanupKind / CleanupItem
├── Localizable.xcstrings   # UI copy, en (source) + zh-Hans + zh-Hant
├── InfoPlist.xcstrings     # localized permission usage descriptions
└── Assets.xcassets/        # app icon
Tests/CruftTests.swift      # matching, path guards, and restore tests
Scripts/check-localization.sh  # String Catalog gate (also runs in CI)
project.yml                 # xcodegen spec
```

## License

MIT. See [LICENSE](./LICENSE).
