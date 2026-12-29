# flutter_app_icons_generator

Generate app icons and splash screens for all Flutter platforms from a single config file. Supports app flavors with zero manual Xcode or Gradle setup.

> **v0.2.3-dev** — Icon generation works on all 6 platforms. Flavors work on Android, iOS and macOS. Splash screen generation is **experimental** (see [Splash Screen](#splash-screen-experimental)).

---

## Platform Support

| Platform | Icons | Flavors | Splash | Limits                                                                             |
| -------- | :---: | :-----: | :----: | ---------------------------------------------------------------------------------- |
| Android  |  ✅   |   ✅    |   🧪   | Splash writes `drawable/splash.png` only; `launch_background.xml` is not edited     |
| iOS      |  ✅   |   ✅    |   🧪   | Splash writes a `LaunchImage` image set only; `LaunchScreen.storyboard` is not edited |
| macOS    |  ✅   |   ✅    |   🧪   | Splash writes a `LaunchImage` image set only; no flavor-specific splash            |
| Web      |  ✅   |   ❌    |   🧪   | Splash is injected into `web/index.html`; flavors use the top-level `icon`          |
| Linux    |  ✅   |   ❌    |   🧪   | Splash writes `linux/splash.png` only; flavors use the top-level `icon`             |
| Windows  |  ✅   |   ❌    |   🧪   | Splash writes `windows/runner/resources/splash.png` only; flavors use the top-level `icon` |

✅ supported · 🧪 experimental · ❌ not supported

---

## Quick Start

### 1. Install

As a dev dependency of your Flutter project (pins the version per project):

```bash
dart pub add --dev flutter_app_icons_generator
```

This adds the following to `pubspec.yaml`:

```yaml
dev_dependencies:
  flutter_app_icons_generator: ^0.2.3-dev
```

Or globally, to use it across projects without touching `pubspec.yaml`:

```bash
dart pub global activate flutter_app_icons_generator
flutter_app_icons_generator --help
```

With a global install, replace `dart run flutter_app_icons_generator` with `flutter_app_icons_generator` in the commands below.

### 2. Initialize config

```bash
dart run flutter_app_icons_generator --init
```

This creates `flutter_app_icons_generator.yml` in your project root. More configs are in [`example/`](example/).

### 3. Set your assets

```yaml
# flutter_app_icons_generator.yml
icon:
  foreground: assets/icon_foreground.png # transparent PNG, min 1024x1024
  background: "#FFFFFF" # hex color or image path

platforms:
  - android
  - ios
```

### 4. Generate

```bash
dart run flutter_app_icons_generator
```

That's it. Icons are generated, platform configs updated automatically.

---

## Icon Modes

**Foreground + background (recommended)** — the tool composites the layers per platform, applies safe-zone padding, and handles format conversion:

```yaml
icon:
  foreground: assets/icon_foreground.png
  background: "#1e1e2e"
  foreground_padding: 0.2 # optional — inset foreground by 20% per side
```

`foreground_padding` controls how much the foreground is inset from the canvas edges during compositing. Expressed as a fraction of the canvas size (0.0–0.5). Defaults to ~0.167 (Android's safe-zone ratio). Set `0.0` for no padding.

**Single image** — your pre-composited image is used as-is, no padding applied:

```yaml
icon:
  all_platforms: assets/icon.png
```

**Platform overrides** — when you need a different asset for a specific platform:

```yaml
icon:
  foreground: assets/icon_foreground.png
  background: "#FFFFFF"
  ios:
    foreground: assets/ios_foreground.png
    background: "#000000"
    foreground_padding: 0.1
  web:
    foreground: assets/web_icon.png
```

---

## App Flavors

Generate separate icons for `dev`, `staging`, `prod`, etc. with automatic build system configuration.

### Config

```yaml
icon:
  foreground: assets/foreground.png
  background: "#FFFFFF"

flavors:
  dev:
    bundle_identifier: com.example.myapp.dev
    icon:
      foreground: assets/dev-foreground.png
      background: "#4CAF50"
  prod:
    bundle_identifier: com.example.myapp
    icon:
      foreground: assets/prod-foreground.png
      background: "#1e1e2e"

platforms:
  - android
  - ios
  - macos
```

### Run with a flavor

```bash
flutter run --flavor dev
flutter run --flavor prod
flutter build ios --flavor prod
flutter build appbundle --flavor prod
```

### What gets generated per flavor

**Android** — icons in `android/app/src/{flavor}/res/` (all mipmap densities + adaptive layers). `build.gradle.kts` is updated with `productFlavors` automatically:

```kotlin
flavorDimensions += listOf("app")
productFlavors {
    create("dev") { dimension = "app"; applicationId = "com.example.myapp.dev" }
    create("prod") { dimension = "app"; applicationId = "com.example.myapp" }
}
```

**iOS** — per-flavor icon assets + xcconfig files + Xcode schemes:

```
ios/Runner/Assets.xcassets/AppIcon-dev.appiconset/
ios/Flutter/Debug-dev.xcconfig
ios/Flutter/Release-dev.xcconfig
ios/Runner.xcodeproj/xcshareddata/xcschemes/dev.xcscheme
```

**macOS** — same mechanism as iOS (xcconfig files in `macos/Flutter/`, Xcode schemes, `AppIcon-{flavor}.appiconset`).

> Flavor icons on web, linux, and windows are not supported — those platforms always use the top-level `icon`.

---

## Splash Screen (Experimental)

Splash generation is experimental. Only **web** shows the splash automatically: the image is written to `web/splash.png` and injected into `web/index.html` with `background_color`. On every other platform the tool writes the image file only (paths in [Platform Support](#platform-support)) and does not edit launch screen files, so you wire the image in yourself. `background_color` is used on web only. The CLI prints a reminder whenever splash is configured.

```yaml
splash:
  image: assets/splash.png
  background_color: "#FFFFFF"
```

Per-flavor splash is also accepted:

```yaml
flavors:
  dev:
    bundle_identifier: com.example.myapp.dev
    icon:
      foreground: assets/dev-foreground.png
      background: "#4CAF50"
    splash:
      image: assets/dev_splash.png
      background_color: "#000000"
```

---

## Configuration Reference

### `icon`

| Field                           | Required | Description                                                      |
| ------------------------------- | -------- | ---------------------------------------------------------------- |
| `all_platforms`                 | Yes\*    | Pre-composited image for all platforms (min 1024×1024, PNG/JPEG) |
| `foreground`                    | Yes\*    | Foreground layer — transparent PNG recommended                   |
| `background`                    | No       | Hex color or image path. Omit to use foreground as-is            |
| `foreground_padding`            | No       | Inset fraction (0.0–0.5). Default: ~0.167 (Android safe zone)    |
| `<platform>.foreground`         | No       | Platform-specific foreground override                            |
| `<platform>.background`         | No       | Platform-specific background override                            |
| `<platform>.foreground_padding` | No       | Platform-specific padding override                               |

When `flavors` are used, a flavor that doesn't set `foreground_padding` inherits the top-level `icon.foreground_padding` and `icon.<platform>.foreground_padding`. Sources and backgrounds are not inherited.

\*Either `all_platforms` **or** `foreground` is required.

### `splash`

| Field              | Required | Description          |
| ------------------ | -------- | -------------------- |
| `image`            | Yes      | Path to splash image |
| `background_color` | No       | Hex background color |

### `flavors.<name>`

| Field               | Required | Description                                                                                  |
| ------------------- | -------- | -------------------------------------------------------------------------------------------- |
| `bundle_identifier` | Yes      | Unique app ID (used as `applicationId` on Android, `PRODUCT_BUNDLE_IDENTIFIER` on iOS/macOS) |
| `icon`              | Yes      | Same structure as top-level `icon`                                                           |
| `splash`            | No       | Same structure as top-level `splash`                                                         |

### `platforms`

```yaml
platforms:
  - android # default
  - ios # default
  - macos
  - web
  - linux
  - windows
```

Defaults to `[android, ios]` when omitted.

---

## Source Image Requirements

| Asset           | Min Size  | Format    | Notes                              |
| --------------- | --------- | --------- | ---------------------------------- |
| `foreground`    | 1024×1024 | PNG, JPEG | Transparent PNG gives best results |
| `background`    | 1024×1024 | PNG, JPEG | Or a hex string like `"#FFFFFF"`   |
| `all_platforms` | 1024×1024 | PNG, JPEG | Used as-is — no padding applied    |
| `splash.image`  | 1024×1024 | PNG, JPEG | Centered on splash screen          |

---

## Output Files

| Platform | Output                                                                     |
| -------- | -------------------------------------------------------------------------- |
| Android  | `android/app/src/main/res/mipmap-*/ic_launcher.png` + adaptive icon layers |
| iOS      | `ios/Runner/Assets.xcassets/AppIcon.appiconset/` (1024×1024 PNG)           |
| macOS    | `macos/Runner/Assets.xcassets/AppIcon.appiconset/` (PNGs, 16–1024px)       |
| Windows  | `windows/runner/resources/app_icon.ico` (ICO, 16–256px)                    |
| Web      | `web/favicon.ico` + `web/icons/Icon-{192,512}.png` + maskable variants     |
| Linux    | `linux/app_icon.png` (512×512 PNG)                                         |

---

## CLI Options

```
dart run flutter_app_icons_generator [options]

--init              Create a default config file
-v, --verbose       Show detailed file paths during generation
--skip-git-check    Skip the warning about uncommitted native file changes
--allow-external-paths  Allow source images outside the project root
-p, --project-root  Path to Flutter project root (default: current directory)
-h, --help          Show help
```

### Exit codes

| Code | Meaning                                                                                                   |
| ---- | --------------------------------------------------------------------------------------------------------- |
| `0`  | Success. Also returned for `--help`, `--init`, and when you answer `N` at a prompt                         |
| `1`  | Invalid arguments, config not found or invalid, unsafe config (see below), or **every** platform failed   |

Every error is printed as a message. The CLI never prints a stack trace.

A run where some platforms succeed and others fail returns `0`. Failed platforms are printed with `❌`, so check the output in CI.

---

## Safety

**Input checks.** These run before any file is written, and a failure exits with code `1`:

- Source image paths (`icon`, `background`, splash, flavors) must stay inside the project root. `../`, absolute paths and symlinks that point outside are rejected. Pass `--allow-external-paths` to opt out.
- Flavor names must match `[a-z][a-zA-Z0-9]*` and must not be a Dart keyword, because they become file names, Gradle flavors, Xcode scheme names and Dart enum values.
- Source images are limited to 50 MiB and 8192x8192 pixels. Empty, truncated and corrupt files are reported as errors.

If one platform fails during generation, the failure is listed with its platform name and the other platforms continue. Files that platform had already written stay on disk, so review `git status`.

The tool edits native project files (see [Files Modified](#files-modified)). It does not keep its own backups, so git is your undo:

1. Run it on a clean git tree. Commit or stash your changes first.
2. Review what changed afterwards with `git diff` (and `git status` for new files).
3. Revert anything you don't want with `git checkout -- <path>` or `git restore <path>`.

Before generating, the CLI warns when `android/`, `ios/`, `macos/`, `linux/`, `windows/` or `web/` have uncommitted changes. It is a warning only; the run continues. Pass `--skip-git-check` to silence it (for example in CI, or when the directory is not a git repository).

---

## Files Modified

Besides writing the icon files listed in [Output Files](#output-files), the tool edits these existing files. Native files are edited structurally (XML DOM for manifests and plists, a pbxproj parser for Xcode projects), and running twice produces identical files.

| Platform | Always                                                                                            | With flavors                                                                                                                                  |
| -------- | ------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------- |
| Android  | `android/app/src/main/AndroidManifest.xml` (`android:icon`), `res/values/colors.xml` (hex `background`) | `android/app/build.gradle.kts` or `build.gradle` (`productFlavors`)                                                                             |
| iOS      | `ios/Runner.xcodeproj/project.pbxproj` (app icon build setting)                                   | `project.pbxproj` (cloned build configs), `ios/Podfile`; creates `ios/Flutter/{Debug,Release,Profile}-<flavor>.xcconfig` and `<flavor>.xcscheme` |
| macOS    | `macos/Runner.xcodeproj/project.pbxproj` (app icon setting, asset catalog; removes legacy `.icns`) | `project.pbxproj`, `macos/Podfile`; creates `macos/Flutter/{Debug,Release,Profile}-<flavor>.xcconfig` and `<flavor>.xcscheme`                  |
| Web      | `web/manifest.json` (`icons`), `web/index.html` (favicon link, and splash when configured)        | —                                                                                                                                             |
| Linux    | `linux/runner/my_application.cc` (window icon), when the expected code is found                   | —                                                                                                                                             |
| Windows  | `windows/runner/Runner.rc` (icon path), when the expected line is found                           | —                                                                                                                                             |
| Dart     | —                                                                                                 | `lib/main.dart` (`main()` returns `FutureOr<void>`); creates `lib/flavors.dart`, `lib/main_<flavor>.dart`, `.vscode/launch.json`               |

Before regenerating, previously generated icon assets for the targeted platforms are deleted.

---

## Existing Asset Detection

If icons were previously generated, the CLI will warn you before overwriting:

```
⚠️  Existing generated assets detected:
   • iOS [dev] AppIcon (AppIcon-dev.appiconset)
   • iOS [prod] AppIcon (AppIcon-prod.appiconset)

These will be removed and regenerated. Continue? [y/N]
```

---

## Troubleshooting

**`Configuration file not found`** — run from your Flutter project root, pass `-p <path>`, or create the file with `--init`.

**`Source image not found` / `Image not found`** — image paths are resolved relative to the directory you run the command from, not the `-p` project root. Run from the project root, or use absolute paths.

**`Image dimensions ... are below minimum 1024x1024`** — export the source at 1024×1024 or larger.

**`Unsupported format`** — only PNG and JPEG are accepted. Convert SVG/WebP first.

**`Missing required fields: ...`** — every listed field is reported at once. Most common: no `icon.foreground`/`icon.all_platforms`, a flavor without `bundle_identifier`, or `foreground_padding` outside 0.0–0.5.

**`Cannot parse pbxproj ...`** — the Xcode project could not be parsed, so it was left untouched. Check that it opens in Xcode, then open an issue with the line and column from the message.

**Linux or Windows icon not picked up** — custom runner code may not match the pattern the tool looks for, and the edit is skipped. Point `my_application.cc` at `app_icon.png` or `Runner.rc` at `resources\\app_icon.ico` by hand.

**Splash not shown on Android/iOS/macOS/Linux/Windows** — expected; see [Splash Screen](#splash-screen-experimental).

---

## License

MIT — see [LICENSE](LICENSE).

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for development setup.
