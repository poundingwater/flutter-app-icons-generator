# 4. Support the Android 12+ SplashScreen API
**Depends on:** 1.

## Summary
Android 12+ ignores `launch_background.xml` for the system splash and draws the app icon on a color. Without explicit config, the splash is wrong on most current devices. Add an `android_12` block.

## Files
- lib/src/config/models/splash_config.dart
- lib/src/config/yaml_section_parsers.dart
- lib/src/config/config_validator.dart
- lib/src/platforms/android/android_splash_generator.dart
- lib/src/platforms/android/android_resource_writer.dart
- test/platforms/android_updater_test.dart

## Steps
- [ ] Model fields: `android_12.image`, `android_12.background_color`, `android_12.icon_background_color`, `android_12.branding_image`, and their `_dark` variants.
- [ ] Write `values-v31/styles.xml` with `android:windowSplashScreenBackground`, `windowSplashScreenAnimatedIcon`, `windowSplashScreenIconBackgroundColor` and `windowSplashScreenBrandingImage`. Merge through the XML DOM and keep existing entries.
- [ ] Write the icon asset at the size the API expects (960×960 canvas, 640 px visible circle for icons with a background, 1152×1152 with 768 px circle for icons without). Record the numbers after checking the Android docs.
- [ ] Default `android_12.image` and `background_color` from the base splash when omitted.
- [ ] Tests with a fixture containing an existing `values-v31/styles.xml`.
- [ ] Meets the "Definition of done for generator tasks" in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, fresh-project build check, semver and CHANGELOG note). Record the result of the fresh-project build check here.
- [ ] Sync docs: update README.md (section plus the `Configuration reference` tables), example/example.md, and add or update an example yml under example/. Confirm `test/integration/example_configs_test.dart` parses it. Add a CHANGELOG.md entry.
- [ ] Run `make verify`.

## Acceptance
- `values-v31` is created or merged without losing user entries.
- Validation rejects unknown `android_12` keys.
- `make verify` passes.
