# Release plan
Current version: 1.0.1. The folders run in this order. A release ships only when its folders are done and the CI fresh-project job is green.

| Release | Folders | What users get |
|---|---|---|
| 1.1.0 | 01-foundation, 02-cli-foundation, 03-config-hardening, 04-config-tooling, 05-ios-icon-compliance | Real-project CI, `--dry-run`, `--strict`, stricter validation, unknown-key warnings, config in `pubspec.yaml`, JSON schema, iOS alpha option |
| 1.2.0 | 06-splash-android, 07-splash-ios, 08-splash-unsupported-platforms, 09-splash-options | Splash that shows on Android (including 12+) and iOS, dark mode, densities, overrides, sizing, flags. `experimental` removed per platform after a manual device check. Deprecation warnings for macOS, Linux, Windows splash |
| 1.3.0 | 10-web-config, 11-flavor-config, 12-icon-extensions | Web splash and manifest options, flavor app name, badge, dart-defines, Android monochrome and notification icons, iOS 18 variants |
| 2.0.0 | `_tasks/02-next-major-release` | Remove deprecated splash outputs, unknown keys become errors |
| Later | `_tasks/03-non-native-flavor-platforms` | Decision on web, Linux and Windows variants |

Order rationale:
- 01 first, so every later change is measured against a real build.
- 01/2 (folders) and 02 (dry-run, logger) come before feature code, so new code lands in the right place and writes through the right path.
- 03 splits the validator and splash models before new rules and fields go in.
- 04/2 (schema) comes before any task that adds a config key, so those tasks update it as they go.
- 05 is early because an App Store rejection is a costly failure.
- Android 12 (06/2) comes before dark mode, because most current devices ignore the older launch background.
