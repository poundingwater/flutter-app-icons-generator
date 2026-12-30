# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.1/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.0.1] - 2026-12-30

### Added

- A warning when flavors are configured and an unflavored `AppIcon.appiconset` exists on iOS or macOS. That set is not regenerated, and builds without `--flavor` still use it.

### Changed

- README and `example/` rewritten and regrouped: source image requirements per mode, flavor `foreground_padding` and per-platform overrides, and corrected path resolution (relative to `--project-root`).
- Redesigned CLI output: section headings, one `✓` line per platform, grouped warnings with indented details, aligned git status, and color when the terminal supports it (honors `NO_COLOR`). `Logger` gains `heading`, `success`, `warning`, `notice` and `listItem`; classes that `implements Logger` must add them.

### Fixed

- Flavors now inherit `foreground_padding` (top-level and per platform) from `icon` when they don't set their own. Previously it was ignored for Android, iOS and macOS when flavors were configured. The `--init` template documents this.

## [1.0.0] - 2026-12-25

### Added

- **Input safety checks** — source image paths that resolve outside the project root (`../`, absolute paths, symlinks) are rejected before anything is written. `--allow-external-paths` opts out.
- **Strict flavor names** — flavor names must match `[a-z][a-zA-Z0-9]*` and not be a Dart keyword.
- **Image limits** — source images above 50 MiB or 8192 px are rejected. Empty and corrupt images give a clear error instead of a decoder failure.
- **No stack traces** — unexpected errors are printed as one-line messages with exit code 1.
- **Windows CI** — the test suite now runs on `windows-latest`.

- **Git safety check** — warns before generating when `android/`, `ios/`, `macos/`, `linux/`, `windows/` or `web/` have uncommitted changes, so edits can be reviewed with `git diff` and reverted. `--skip-git-check` silences the warning.
- **Splash experimental notice** — the CLI prints that splash generation is experimental whenever a splash is configured.

### Changed

- **Minimum Dart SDK raised to 3.11.0** (was 3.0.0).
- **Xcode projects are edited with a structural pbxproj parser** instead of regex. Unrelated formatting in `project.pbxproj` is preserved.
- **`AndroidManifest.xml` and `colors.xml` are edited with `package:xml`**. Comments, whitespace and unrelated attributes are preserved.
- **Splash screen is documented as experimental.** Only web shows the splash automatically; other platforms get image files only.

### Fixed

- **iOS and macOS app extensions build with flavors** — app extensions, watch apps and app clips now get `Debug/Release/Profile-<flavor>` configurations cloned from their own settings, and their bundle ID is re-prefixed with the flavor's `bundle_identifier` (e.g. `com.example.app.dev.ShareExt`). Previously `flutter build ios --flavor` failed with "Couldn't load Info dictionary" and a bundle ID prefix error.
- **New flavors are added to `lib/flavors.dart`** — while the file still matches generated output, re-running adds new flavors to `enum Flavor`. An edited file is left alone and the missing values are listed. Previously the new `lib/main_<flavor>.dart` referenced an undefined `Flavor` value.
- **Linux icon insertion fallback** — when `my_application.cc` has no `gtk_window_set_default_size` call, the icon call is inserted before `gtk_widget_show(GTK_WIDGET(window));`, or after the `GtkWindow* window = ...;` declaration. Previously the icon was skipped with "could not locate icon insertion point".
- **Relative source images resolve against `--project-root`** — `foreground`, `background` and splash `image` paths no longer depend on the current directory. A missing source now exits non-zero before any native file is changed.

- **iOS and macOS icon setting scoped to the Runner target** — `ASSETCATALOG_COMPILER_APPICON_NAME` is no longer overwritten in `RunnerTests` or extension targets.
- **macOS asset catalog linking** — `Assets.xcassets` is added to the Runner target's Resources build phase, not another target's.
- **macOS legacy `.icns` cleanup** — old `.icns` files and their pbxproj references are removed when switching to the asset catalog icon set.
- **Web splash idempotency** — re-running no longer adds stray indentation to `web/index.html` on every run.

## [0.2.3-dev]

### Added

- **`foreground_padding` config** — control how much the foreground is inset from the canvas edges (0.0–0.5), supports decimal fractions and percentage strings (e.g. `"20%"`)
- **Example config files** — added all possible configuration examples in `example/` for reference (all_platforms, image background, padding, splash, platform overrides, flavors with overrides, flavors with splash)

### Improved

- **Config validation error messages** — collected all errors before throwing so users can fix them in one pass; clearer messaging for missing fields and invalid ranges

## [0.2.1-dev]

### Added

- **Flavor Dart scaffolding** — generates `lib/flavors.dart`, `lib/main_<flavor>.dart` entry points, and updates `main.dart` to use `FutureOr<void>`
- **IDE launch configurations** — auto-generates `.vscode/launch.json` with per-flavor Debug/Profile/Release entries
- **Xcode build configurations** — clones existing Debug/Release/Profile configs for each flavor in both iOS and macOS `project.pbxproj`, enabling `flutter run --flavor` out of the box

### Fixed

- **macOS icons** — replaced broken `.icns`-in-asset-catalog approach with individual PNGs at all required sizes/scales (the Apple-recommended asset catalog method)
- **macOS flavor builds** — flavor xcconfigs now include `AppInfo.xcconfig` so `PRODUCT_NAME` is inherited correctly
- **Xcode pbxproj patching** — removed `ASSETCATALOG_COMPILER_APPICON_NAME` and `PRODUCT_BUNDLE_IDENTIFIER` from cloned buildSettings so xcconfig values take precedence
- **Windows `.rc` escaping** — corrected icon path to use `resources\\app_icon.ico` (proper C-style escaping)

## [0.2.0-dev]

### Added

- **App Flavors support** for Android, iOS, and macOS
  - Per-flavor icon generation with separate asset directories
  - `bundle_identifier` field (required, unique per flavor)
  - Android: auto-configures `productFlavors` in `build.gradle.kts` / `build.gradle`
  - iOS: generates per-flavor xcconfig files, Xcode schemes, and `AppIcon-{flavor}.appiconset`
  - macOS: generates per-flavor xcconfig files, Xcode schemes, and `AppIcon-{flavor}.appiconset`
- Existing asset detection with interactive `[y/N]` prompt before overwriting
- `--init` now prompts `[y/N]` when config file already exists (overwrites on confirm)
- Validation: `bundle_identifier` required for all flavors, must be unique
- Validation: top-level `icon` required when non-flavor platforms (web, linux, windows) are configured
- Example files for pub.dev (`example/` directory)

### Fixed

- Linux updater now correctly finds `my_application.cc` in `linux/runner/` (not just `linux/`)
- iOS updater no longer overwrites `project.pbxproj` icon settings when running per-flavor generation (xcconfigs handle it)

### Changed

- `FlavorConfig` now requires `bundleIdentifier` field
- `FlavorParser` validates uniqueness of `bundle_identifier` across flavors
- macOS icon generator outputs to flavor-specific `AppIcon-{flavor}.appiconset` when flavors are active
- `CliRunner` accepts optional `promptOverride` parameter for testability

## [0.1.0-dev.2]

### Added

- Initial project scaffolding and package structure
- CLI entry point with `--init`, `--verbose`, and `--help` flags
- Configuration file schema and YAML parser (not yet functional)
- Core architecture: generator interfaces, platform updater contracts, image processor abstractions
- Placeholder implementations for all 6 platforms
