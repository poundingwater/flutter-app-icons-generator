# 3. Add dark mode splash variant
**Depends on:** 1, 2.

## Summary
Add `image_dark` and `background_color_dark`. Maps to Android `drawable-night` and `values-night`, iOS dark appearance entries in the asset catalog, and (web) see `03-web-config/todo_2`.

## Files
- lib/src/config/models/splash_config.dart
- lib/src/config/yaml_section_parsers.dart
- lib/src/config/config_validator.dart
- lib/src/config/config_printer.dart
- lib/src/platforms/android/android_splash_generator.dart
- lib/src/platforms/ios/ios_splash_generator.dart
- lib/src/platforms/macos/macos_splash_generator.dart
- test/config/config_validator_test.dart
- test/platforms/android_updater_test.dart
- test/platforms/ios_updater_test.dart

## Steps
- [ ] Add `imageDark` and `backgroundColorDark` to `SplashConfig`, including `copyWith`, equality, `hashCode` and `toString`. Keep the file under 200 lines, split if needed.
- [ ] Parse and validate the new keys. Require that `image_dark` only exists together with `image`.
- [ ] Android: `drawable-night/splash.png`, `values-night/colors.xml`. iOS: `appearances` entries with `luminosity: dark` in the `LaunchImage` and color set `Contents.json`.
- [ ] Print the new fields in `ConfigPrinter` and the template.
- [ ] Meets the "Definition of done for generator tasks" in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, fresh-project build check, semver and CHANGELOG note). Record the result of the fresh-project build check here.
- [ ] Sync docs: update README.md (section plus the `Configuration reference` tables), example/example.md, and add or update an example yml under example/. Confirm `test/integration/example_configs_test.dart` parses it. Add a CHANGELOG.md entry.
- [ ] Run `make verify`.

## Acceptance
- Dark fields are optional and ignored when absent.
- Fixtures show night resources on Android and dark appearances on iOS.
- `make verify` passes.
