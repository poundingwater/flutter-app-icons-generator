# 1. Per-flavor app display name
**Depends on:** 03-config-hardening/todo_3, 04-config-tooling/todo_2.
## Summary
The most common flavor need is a different launcher name such as `MyApp Dev`. Add `flavors.<name>.app_name`. Prefer tool-owned files per flavor over editing Gradle, and fall back to the existing patchers only when that is not reliable.
## Files
- lib/src/flavors/flavor_model.dart
- lib/src/flavors/flavor_parser.dart
- lib/src/flavors/flavor_printer.dart
- lib/src/flavors/flavor_dart_templates.dart
- lib/src/config/validation/flavor_validator.dart (created or moved by an earlier task)
- lib/src/config/known_keys.dart (created or moved by an earlier task)
- lib/src/platforms/android/manifest/android_manifest_updater.dart (moved)
- lib/src/platforms/android/resources/android_app_name_writer.dart (new)
- lib/src/platforms/android/gradle/android_gradle_kts_patcher.dart (moved, fallback only)
- lib/src/platforms/android/gradle/android_gradle_groovy_patcher.dart (moved, fallback only)
- lib/src/platforms/ios/flavor/ios_xcconfig_generator.dart (moved)
- lib/src/platforms/macos/flavor/macos_xcconfig_generator.dart (moved)
- test/flavors/flavor_parser_test.dart
- test/platforms/android/android_manifest_updater_test.dart (created or moved by an earlier task)
## Steps
- [ ] Android: write `res/values/faig_strings.xml` with `faig_app_name` in each flavor's source set, and set `android:label="@string/faig_app_name"` in the manifest with the XML DOM (one edit). Main also needs a `faig_app_name` holding the original label, so flavors without a name still build. Use Gradle `resValue` only if this cannot work, and record why.
- [ ] iOS and macOS: define `FAIG_APP_DISPLAY_NAME` in each flavor xcconfig and set `CFBundleDisplayName = $(FAIG_APP_DISPLAY_NAME)` in `Info.plist` through the plist DOM, only when the user has not customized the key. Every configuration must define the variable, or the name shows empty. Record how non-flavored builds are handled.
- [ ] Escape XML and plist special characters. Test with `&`, quotes and non-ASCII.
- [ ] Expose the name in `lib/flavors.dart` (`F.appName`), see `flavor_dart_templates.dart`.
- [ ] Meets the Definition of done for generator tasks in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, writes visible to `--dry-run`, warnings through `Logger.warning`, a case in the CI fresh-project job, CHANGELOG semver note).
- [ ] Sync docs and schema: README.md (section and `Configuration reference` tables), example/example.md, an example yml under example/ (confirm `test/integration/example_configs_test.dart` parses it), the `--init` template, `lib/src/config/known_keys.dart`, the JSON schema, and a CHANGELOG.md entry.
- [ ] Run `make verify`.
## Acceptance
- `flutter run --flavor dev` shows the flavor name on the launcher, verified in the CI build and once on a device.
- Special characters do not break the build files.
- `make verify` passes.
