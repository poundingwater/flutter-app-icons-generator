# Native-file fixtures

Real files from `flutter create`, used by tests that patch native project files.
They replace inline snippets where a real file is more faithful.

- Flutter: 3.50.1 (stable, revision ae9b586f34)
- Dart: 3.14.0
- Command: `flutter create --org com.example --platforms=android,ios,macos,linux,windows,web sample_app`

Generating fixtures needs the Flutter SDK once, as a developer step. The package
and its tests stay pure Dart.

## Layout

- `base/`: files shared by every fixture project, in Flutter project layout.
- `variants/ios/`, `variants/macos/`: four `project.pbxproj` variants each, plus parser-only extras (see below).
- `variants/android/build.gradle`: Groovy build script (base has the Kotlin one).

Load them with `test/helpers/fixture_loader.dart` (`FixtureLoader.createProject`).

## pbxproj variants

| Variant | Origin |
| --- | --- |
| `with_runner_tests` | Unmodified `flutter create` output (current templates always add `RunnerTests`). |
| `default` | `with_runner_tests` with the `RunnerTests` target, group, phases, configs and proxies removed. Matches older templates. |
| `with_extension` | `with_runner_tests` plus a copy of the `RunnerTests` object graph renamed `ShareExtension`, with product type `app-extension`. |
| `flavored` | `with_runner_tests` after running this tool with `example/flutter_app_icons_generator_with_flavors.yml` (flavors `dev` and `prod`). |

All variants pass `plutil -lint`.

## Hand-written files

- `base/ios/Podfile`: `flutter create` does not write a Podfile until `pod install`. This is the standard Flutter template, with the `RunnerTests` block.
- `variants/android/build.gradle`: Groovy form of the Kotlin script. Current templates only emit Kotlin.

Parser-only extras (hand-sanitized, not used by `FixtureLoader`): `ios/cocoapods_legacy.pbxproj` (objectVersion 46, CocoaPods script phase, unicode and escapes) and `macos/spm_packages.pbxproj` (Swift package references).
