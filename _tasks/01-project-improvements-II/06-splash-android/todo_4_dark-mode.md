# 4. Dark mode splash (shared fields, Android output)
**Depends on:** 1, 2, 3.
## Summary
Add `image_dark` and `background_color_dark` to the shared splash config and write the Android night resources. iOS and web read the same fields in 07-splash-ios/todo_3 and 10-web-config/todo_2.
## Files
- lib/src/config/models/splash/splash_config.dart (moved by 03-config-hardening/todo_1)
- lib/src/config/models/splash/splash_android12_config.dart (from task 2)
- lib/src/config/yaml_splash_section_parser.dart (created or moved by an earlier task)
- lib/src/config/validation/splash_validator.dart (created or moved by an earlier task)
- lib/src/config/config_printer.dart
- lib/src/config/known_keys.dart (created or moved by an earlier task)
- lib/src/platforms/android/splash/android_splash_generator.dart (moved)
- lib/src/platforms/android/splash/android_launch_theme_editor.dart (from task 1)
- test/platforms/android/android_splash_test.dart (created or moved by an earlier task)
- test/config/config_validator_test.dart
## Steps
- [ ] Add `imageDark` and `backgroundColorDark` to `SplashConfig`, with `copyWith`, equality, `hashCode` and `toString`. Add the `_dark` variants to `android_12` (`image_dark`, `background_color_dark`, `icon_background_color_dark`).
- [ ] Parse and validate. `image_dark` only with `image`.
- [ ] Output: `drawable-night-<density>/faig_splash.png`, `values-night/faig_splash.xml` (dark color), `values-night-v31/faig_launch_theme.xml` for Android 12. Apply the same one-item `windowBackground` edit to `values-night/styles.xml` (it exists in the Flutter template).
- [ ] Cleanup: removing dark config removes the night files.
- [ ] Print the new fields in `ConfigPrinter` and the template.
- [ ] Meets the Definition of done for generator tasks in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, writes visible to `--dry-run`, warnings through `Logger.warning`, a case in the CI fresh-project job, CHANGELOG semver note).
- [ ] Sync docs and schema: README.md (section and `Configuration reference` tables), example/example.md, an example yml under example/ (confirm `test/integration/example_configs_test.dart` parses it), the `--init` template, `lib/src/config/known_keys.dart`, the JSON schema, and a CHANGELOG.md entry.
- [ ] Run `make verify`.
## Acceptance
- Dark fields are optional and ignored when absent.
- Fixtures show night resources, and removing the config removes them.
- `make verify` passes.
