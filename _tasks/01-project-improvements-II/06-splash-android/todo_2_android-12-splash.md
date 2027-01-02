# 2. Android 12+ SplashScreen API
**Depends on:** 1.
## Summary
Android 12+ ignores `windowBackground` for the system splash and draws the app icon on a color. Without explicit config, the splash is wrong on most current devices. Add an `android_12` block.
## Files
- lib/src/config/models/splash/splash_android12_config.dart (new)
- lib/src/config/yaml_splash_section_parser.dart (created or moved by an earlier task)
- lib/src/config/validation/splash_validator.dart (created or moved by an earlier task)
- lib/src/config/known_keys.dart (created or moved by an earlier task)
- lib/src/platforms/android/splash/android_splash_generator.dart (moved)
- lib/src/platforms/android/splash/android_v31_theme_writer.dart (new)
- test/platforms/android/android_v31_splash_test.dart (new)
- test/fixtures/variants (existing `values-v31/styles.xml` fixture, new)
## Steps
- [ ] Model fields: `android_12.image`, `android_12.background_color`, `android_12.icon_background_color`, `android_12.branding_image`. Dark variants come with task 4.
- [ ] `values-v31` approach. Resources of one qualifier replace, not merge: a `LaunchTheme` in `values-v31` must repeat the parent and `windowBackground`. Rule: if no file in `values-v31` defines `LaunchTheme`, write our own `values-v31/faig_launch_theme.xml`. If the user has one, merge our items into it through the XML DOM and keep their entries. Record the chosen behavior.
- [ ] Items: `android:windowSplashScreenBackground`, `windowSplashScreenAnimatedIcon`, `windowSplashScreenIconBackgroundColor`, `windowSplashScreenBrandingImage`.
- [ ] Icon asset size. Check the Android docs and record. Expected: icon with an icon background, 240dp canvas with a 160dp circle (960 px and 640 px at xxxhdpi). Icon without a background, 288dp canvas with a 192dp circle (1152 px and 768 px).
- [ ] Default `android_12.image` and `background_color` from the base splash when omitted.
- [ ] Tests with a fixture that has an existing `values-v31/styles.xml`, one without, and flavors.
- [ ] Add the case to the CI job. Build for API 31+ emulator is not needed in CI, a successful `flutter build apk` is.
- [ ] Meets the Definition of done for generator tasks in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, writes visible to `--dry-run`, warnings through `Logger.warning`, a case in the CI fresh-project job, CHANGELOG semver note).
- [ ] Sync docs and schema: README.md (section and `Configuration reference` tables), example/example.md, an example yml under example/ (confirm `test/integration/example_configs_test.dart` parses it), the `--init` template, `lib/src/config/known_keys.dart`, the JSON schema, and a CHANGELOG.md entry.
- [ ] Run `make verify`.
## Acceptance
- `values-v31` is created or merged without losing user entries.
- Validation rejects unknown `android_12` keys.
- `make verify` passes.
