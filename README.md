# flutter_app_icons_generator

Generate app icons for every Flutter platform from one config file, with app flavors (`dev`, `staging`, `prod`) wired into Android, iOS and macOS for you. No manual Xcode or Gradle edits.

- **Icons:** Android, iOS, macOS, Web, Linux, Windows.
- **Flavors:** Android, iOS, macOS.
- **Splash screens:** experimental. See [Splash screen](#splash-screen-experimental).

Requires Dart SDK 3.11 or newer.

## Contents

- [Quick start](#quick-start)
- [Platform support](#platform-support)
- [Configure icons](#configure-icons)
- [Configure flavors](#configure-flavors)
- [Splash screen (experimental)](#splash-screen-experimental)
- [Configuration reference](#configuration-reference)
- [CLI](#cli)
- [Safety and files modified](#safety-and-files-modified)
- [Troubleshooting](#troubleshooting)

---

## Quick start

**1. Install.** Pick one:

```bash
# Per project (pins the version)
dart pub add --dev flutter_app_icons_generator

# Or globally
dart pub global activate flutter_app_icons_generator
```

With a global install, run `flutter_app_icons_generator` instead of `dart run flutter_app_icons_generator` in every command below.

**2. Commit your work.** The tool edits native project files. Git is your undo (see [Safety](#safety-and-files-modified)).

**3. Create the config.**

```bash
dart run flutter_app_icons_generator --init
```

This writes `flutter_app_icons_generator.yml` in your project root. Ready-made variants are in [`example/`](example/).

**4. Point it at your images.**

```yaml
# flutter_app_icons_generator.yml
icon:
  foreground: assets/icon_foreground.png # transparent PNG, at least 1024x1024
  background: "#FFFFFF" # hex color or image path

platforms:
  - android
  - ios
```

**5. Generate.**

```bash
dart run flutter_app_icons_generator
```

Icons are written and native configs are updated. Review the result with `git diff`.

---

## Platform support

| Platform | Icons | Flavors | Splash | Icon output                                                           |
| -------- | :---: | :-----: | :----: | --------------------------------------------------------------------- |
| Android  |  ✅   |   ✅    |   🧪   | `android/app/src/main/res/mipmap-*/ic_launcher.png` + adaptive layers |
| iOS      |  ✅   |   ✅    |   🧪   | `ios/Runner/Assets.xcassets/AppIcon.appiconset/` (1024×1024)          |
| macOS    |  ✅   |   ✅    |   🧪   | `macos/Runner/Assets.xcassets/AppIcon.appiconset/` (16–1024 px)       |
| Web      |  ✅   |   ❌    |   🧪   | `web/favicon.ico`, `web/icons/Icon-{192,512}.png` + maskable variants |
| Linux    |  ✅   |   ❌    |   🧪   | `linux/app_icon.png` (512×512)                                        |
| Windows  |  ✅   |   ❌    |   🧪   | `windows/runner/resources/app_icon.ico` (16–256 px)                   |

✅ supported · 🧪 experimental · ❌ not supported. Web, Linux and Windows always use the top-level `icon`, even when flavors are configured.

`platforms` defaults to `[android, ios]` when omitted.

---

## Configure icons

### Foreground + background (recommended)

The tool composites the layers for each platform, applies safe-zone padding and converts formats.

```yaml
icon:
  foreground: assets/icon_foreground.png
  background: "#1e1e2e" # hex color or image path
  foreground_padding: 0.2 # optional
```

`foreground_padding` insets the foreground from each canvas edge, as a fraction of the canvas (0.0–0.5, or a string like `"20%"`). The default is about 0.167, Android's safe-zone ratio. Use `0.0` for no padding.

### Single image

A pre-composited image is used as-is, with no padding.

```yaml
icon:
  all_platforms: assets/icon.png
```

### Per-platform overrides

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

### Source images

Which files you need depends on the mode. The sample files named below are in [`example/assets/`](example/assets/) (all 1024×1024 PNG). Foregrounds are white on a transparent background, so they look blank on a white page.

| Mode                      | Files you provide                                                | Config                                                              |
| ------------------------- | ---------------------------------------------------------------- | ------------------------------------------------------------------- |
| Color background          | `foreground.png` (transparent)                                   | `foreground: assets/foreground.png`, `background: "#4CAF50"`        |
| Image background          | `foreground.png` + `background.png`                              | `foreground: assets/foreground.png`, `background: assets/background.png` |
| One finished image        | `all-platforms.png` (logo already on its background)             | `all_platforms: assets/all-platforms.png`                           |
| Flavors (`dev` and `prod`)| One foreground per flavor, e.g. `dev-foreground.png`, `prod-foreground.png`, plus a background (color or image) per flavor or from top-level `icon` | `flavors.dev.icon.foreground: assets/dev-foreground.png`, `flavors.prod.icon.foreground: assets/prod-foreground.png` |

Flavors do not inherit sources from the top-level `icon`, so each flavor sets its own `foreground` (and `background`).

**No need to pad the foreground image.** Adjust padding with `foreground_padding`, globally, per flavor or per platform.

| Asset                                       | Minimum   | Format    | Notes                                 |
| ------------------------------------------- | --------- | --------- | ------------------------------------- |
| `foreground`, `background`, `all_platforms` | 1024×1024 | PNG, JPEG | Transparent PNG foreground works best |
| `splash.image`                              | 1024×1024 | PNG, JPEG | Centered on the splash screen         |

Maximum is 50 MiB and 8192×8192 px. Paths are relative to the project root (`-p`) and must stay inside it.

---

## Configure flavors

Add a `flavors` block to get one icon set per environment, plus the build setup that makes `--flavor` work.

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
      foreground_padding: 0.2 # optional, applies to all platforms of this flavor
      android:
        foreground_padding: 0.1 # optional, Android only
      ios:
        background: "#388E3C" # optional, iOS only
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

Then run your app:

```bash
flutter run --flavor dev
flutter build appbundle --flavor prod
flutter build ios --flavor prod
```

Rules:

- Flavor names must match `[a-z][a-zA-Z0-9]*` and cannot be a Dart keyword. They become file names, Gradle flavors, Xcode schemes and enum values.
- A flavor that omits `foreground_padding` inherits it from the top-level `icon` (and `icon.<platform>`). Sources and backgrounds are not inherited.
- On iOS and macOS, the unflavored `AppIcon.appiconset` is not regenerated. Builds without `--flavor` still use it, and the CLI warns you.
- App extensions, watch apps and app clips get their own flavor build configurations, and their bundle IDs are prefixed with the flavor's `bundle_identifier`.

### What is generated per flavor

| Platform | Result                                                                                                                                   |
| -------- | ---------------------------------------------------------------------------------------------------------------------------------------- |
| Android  | Icons in `android/app/src/<flavor>/res/`, and `productFlavors` added to `build.gradle.kts` or `build.gradle`                             |
| iOS      | `AppIcon-<flavor>.appiconset`, `ios/Flutter/{Debug,Release,Profile}-<flavor>.xcconfig`, `<flavor>.xcscheme`, cloned build configurations |
| macOS    | Same as iOS, under `macos/`                                                                                                              |
| Dart     | `lib/flavors.dart` (`Flavor` enum and `F` helper), `lib/main_<flavor>.dart` entry points, `.vscode/launch.json`                          |

Re-running adds new flavors to `lib/flavors.dart` while the file still matches generated output. If you edited it, the file is left alone and the missing values are listed.

---

## Splash screen (experimental)

```yaml
splash:
  image: assets/splash.png
  background_color: "#FFFFFF" # web only
```

Only **web** shows the splash on its own: the image goes to `web/splash.png` and is injected into `web/index.html`. On other platforms the tool writes the image file only and does not edit launch screen files, so you wire it in yourself. The CLI prints a reminder whenever a splash is configured.

| Platform | Written                                                       |
| -------- | ------------------------------------------------------------- |
| Android  | `drawable/splash.png` (`launch_background.xml` untouched)     |
| iOS      | `LaunchImage` image set (`LaunchScreen.storyboard` untouched) |
| macOS    | `LaunchImage` image set (no per-flavor splash)                |
| Linux    | `linux/splash.png`                                            |
| Windows  | `windows/runner/resources/splash.png`                         |

Flavors accept their own `splash` block with the same fields.

---

## Configuration reference

### `icon`

| Field                           | Required | Description                                               |
| ------------------------------- | -------- | --------------------------------------------------------- |
| `all_platforms`                 | Yes\*    | Pre-composited image for all platforms                    |
| `foreground`                    | Yes\*    | Foreground layer, transparent PNG recommended             |
| `background`                    | No       | Hex color or image path. Omit to use the foreground as-is |
| `foreground_padding`            | No       | Inset fraction, 0.0–0.5. Default ~0.167                   |
| `<platform>.foreground`         | No       | Platform-specific foreground                              |
| `<platform>.background`         | No       | Platform-specific background                              |
| `<platform>.foreground_padding` | No       | Platform-specific padding                                 |

\*Set `all_platforms` **or** `foreground`.

### `splash`

| Field              | Required | Description          |
| ------------------ | -------- | -------------------- |
| `image`            | Yes      | Path to splash image |
| `background_color` | No       | Hex color (web only) |

### `flavors.<name>`

| Field               | Required | Description                                                                             |
| ------------------- | -------- | --------------------------------------------------------------------------------------- |
| `bundle_identifier` | Yes      | App ID. Becomes `applicationId` on Android and `PRODUCT_BUNDLE_IDENTIFIER` on iOS/macOS |
| `icon`              | Yes      | Same structure as top-level `icon`                                                      |
| `splash`            | No       | Same structure as top-level `splash`                                                    |

### `platforms`

A list of `android`, `ios`, `macos`, `web`, `linux`, `windows`. Default: `[android, ios]`.

---

## CLI

```
dart run flutter_app_icons_generator [options]

--init                  Create a default config file
-p, --project-root      Flutter project root (default: current directory)
-v, --verbose           Show detailed file paths
--skip-git-check        Skip the uncommitted-changes warning
--allow-external-paths  Allow source images outside the project root
-h, --help              Show help
```

| Exit code | Meaning                                                                                        |
| --------- | ---------------------------------------------------------------------------------------------- |
| `0`       | Success. Also returned for `--help`, `--init`, and when you answer `N` at the overwrite prompt |
| `1`       | Invalid arguments, missing or invalid config, unsafe config, or **every** platform failed      |

Errors print as one-line messages, never stack traces. If some platforms succeed and others fail, the exit code is `0` and failed platforms are marked `❌`, so check the output in CI.

If icons were generated before, the CLI lists them and asks `Continue? [y/N]` before removing and regenerating them.

---

## Safety and files modified

The tool edits native project files and keeps no backups. Use git:

1. Run on a clean tree. Commit or stash first. The CLI warns about uncommitted changes in `android/`, `ios/`, `macos/`, `linux/`, `windows/` and `web/`. Pass `--skip-git-check` to silence it (for CI, or when the project is not a git repository).
2. Review afterwards with `git diff` and `git status`.
3. Undo with `git restore <path>`.

Checks that run before anything is written (failure exits with `1`):

- Source paths must stay inside the project root. `../`, absolute paths and symlinks pointing outside are rejected unless you pass `--allow-external-paths`.
- Flavor names must be valid (see [flavors](#configure-flavors)).
- Images must be non-empty, readable, and within the size limits.

If one platform fails, the others continue. Files that platform had already written stay on disk, so check `git status`.

Native files are edited structurally (XML DOM for manifests and plists, a parser for `project.pbxproj`). Running twice gives identical files. Previously generated icon assets for the targeted platforms are deleted before regenerating.

| Platform | Existing files edited                                                              | Extra, with flavors                                                                          |
| -------- | ---------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------- |
| Android  | `AndroidManifest.xml` (`android:icon`), `res/values/colors.xml` (hex `background`) | `android/app/build.gradle.kts` or `build.gradle`                                             |
| iOS      | `ios/Runner.xcodeproj/project.pbxproj`                                             | `project.pbxproj`, `ios/Podfile`                                                             |
| macOS    | `macos/Runner.xcodeproj/project.pbxproj` (also removes legacy `.icns`)             | `project.pbxproj`, `macos/Podfile`                                                           |
| Web      | `web/manifest.json`, `web/index.html` (favicon link, and splash if configured)     | none                                                                                         |
| Linux    | `linux/runner/my_application.cc` (window icon), if the expected code is found      | none                                                                                         |
| Windows  | `windows/runner/Runner.rc` (icon path), if the expected line is found              | none                                                                                         |
| Dart     | none                                                                               | `lib/main.dart` (`main()` returns `FutureOr<void>`), plus the new files listed under flavors |

---

## Troubleshooting

| Message or symptom                                 | Fix                                                                                                                                                                                 |
| -------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `Configuration file not found`                     | Run from the project root, pass `-p <path>`, or create the file with `--init`.                                                                                                      |
| `Source image not found`                           | Paths resolve against the project root (`-p`), not the current directory. Check the path and spelling.                                                                              |
| Source path rejected as outside the project        | Move the image into the project, or pass `--allow-external-paths`.                                                                                                                  |
| `Image dimensions ... are below minimum 1024x1024` | Export the source at 1024×1024 or larger.                                                                                                                                           |
| `Unsupported format`                               | Only PNG and JPEG are accepted. Convert SVG or WebP first.                                                                                                                          |
| `Missing required fields: ...`                     | All problems are listed at once. Common causes: no `icon.foreground` or `all_platforms`, a flavor without `bundle_identifier`, or `foreground_padding` outside 0.0–0.5.             |
| Invalid flavor name                                | Use `[a-z][a-zA-Z0-9]*` and avoid Dart keywords.                                                                                                                                    |
| `Cannot parse pbxproj ...`                         | The file was left untouched. Check that it opens in Xcode, then open an issue with the line and column from the message.                                                            |
| Linux or Windows icon not picked up                | Custom runner code did not match what the tool looks for, so the edit was skipped. Set `app_icon.png` in `my_application.cc`, or `resources\\app_icon.ico` in `Runner.rc`, by hand. |
| Old icon shows on iOS or macOS with flavors        | You built without `--flavor`. The unflavored `AppIcon.appiconset` is not regenerated. Build with `--flavor <name>`.                                                                 |
| Splash not shown outside web                       | Expected. See [Splash screen](#splash-screen-experimental).                                                                                                                         |

---

## License and contributing

MIT, see [LICENSE](LICENSE). Development setup is in [CONTRIBUTING.md](CONTRIBUTING.md).
