# 1. Add per-flavor app display name
**Depends on:** 01-config-hardening/todo_2.

## Summary
The most common flavor need is a different launcher name such as `MyApp Dev`. Add `flavors.<name>.app_name`. Android: `resValue` or string resource. iOS and macOS: `CFBundleDisplayName` through the xcconfig.

## Files
- lib/src/flavors/flavor_model.dart
- lib/src/flavors/flavor_parser.dart
- lib/src/config/config_validator.dart
- lib/src/platforms/android/android_gradle_kts_patcher.dart
- lib/src/platforms/android/android_gradle_groovy_patcher.dart
- lib/src/platforms/android/android_manifest_updater.dart
- lib/src/platforms/ios/ios_xcconfig_generator.dart
- lib/src/platforms/macos/macos_xcconfig_generator.dart
- lib/src/flavors/flavor_printer.dart
- test/flavors/flavor_parser_test.dart
- test/platforms/android_manifest_updater_test.dart

## Steps
- [ ] Android: `resValue "string", "app_name", "<name>"` in the flavor block and `android:label="@string/app_name"` in the manifest. Keep existing manifest edits via the XML DOM.
- [ ] iOS and macOS: `APP_DISPLAY_NAME` in each flavor xcconfig, and `CFBundleDisplayName = $(APP_DISPLAY_NAME)` in Info.plist only when the value is not already set by the user.
- [ ] Escape XML and Gradle special characters. Test with `&`, quotes and non-ASCII.
- [ ] Expose the name in `lib/flavors.dart` (`F.appName`), see `flavor_dart_templates.dart`.
- [ ] Meets the "Definition of done for generator tasks" in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, fresh-project build check, semver and CHANGELOG note). Record the result of the fresh-project build check here.
- [ ] Sync docs: update README.md (section plus the `Configuration reference` tables), example/example.md, and add or update an example yml under example/. Confirm `test/integration/example_configs_test.dart` parses it. Add a CHANGELOG.md entry.
- [ ] Run `make verify`.

## Acceptance
- `flutter run --flavor dev` shows the flavor name on the launcher.
- Special characters do not break the build files.
- `make verify` passes.
