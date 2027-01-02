# 1. Android: show the splash image and background color at launch
**Depends on:** 03-config-hardening/todo_5, 01-foundation/todo_1.
## Summary
The tool writes `drawable/splash.png` and nothing references it, and `background_color` is ignored on Android. Make the launch window show both, using files the tool owns (prefix `faig_`, from flutter_app_icons_generator) and one minimal edit to the user's `styles.xml`. Splash is labeled experimental, so the old `drawable/splash.png` output may change, and the CHANGELOG records it.
## Files
- lib/src/platforms/android/splash/android_splash_generator.dart (moved by 01-foundation/todo_2)
- lib/src/platforms/android/splash/android_launch_drawable_writer.dart (new)
- lib/src/platforms/android/splash/android_launch_theme_editor.dart (new)
- lib/src/platforms/android/resources/android_resource_writer.dart (moved)
- lib/src/core/asset_cleaner.dart
- lib/src/cli/splash_notice_step.dart
- test/platforms/android/android_splash_test.dart (new)
- test/fixtures/base/android (Flutter template `styles.xml`, `launch_background.xml`)
## Steps
- [ ] Own files, per source set (`android/app/src/main/res` and `android/app/src/<flavor>/res`): `drawable/faig_launch_background.xml` (layer-list with the color and a centered `@drawable/faig_splash`), `drawable/faig_splash.png`, and `values/faig_splash.xml` with the color `faig_splash_background`. Do not edit the user's `colors.xml` or `launch_background.xml`.
- [ ] Minimal edit through `package:xml`: in `values/styles.xml` (and `values-night/styles.xml` when it exists) change `LaunchTheme`'s `android:windowBackground` from `@drawable/launch_background` to `@drawable/faig_launch_background`. Only when the item has the Flutter template value or already has ours. Otherwise skip the file and list it in a warning.
- [ ] Flavors: a flavor source set file overrides the main one of the same name, so per-flavor splash needs no per-flavor `styles.xml` edit.
- [ ] Fallback: if `styles.xml` points to `faig_launch_background`, the drawable must exist in main for every flavor. When only some flavors (or none at the top level) have a splash, write a main `faig_launch_background.xml` that reproduces the template (`?android:colorBackground`), so flavors without a splash still build. Record how the resolver from 03-config-hardening/todo_5 reports this.
- [ ] Clean `faig_*` outputs through `asset_cleaner.dart` when the splash is removed from config. Stop writing `drawable/splash.png` and remove the old file when it carries our generated content.
- [ ] Update `SplashNoticeStep`: Android is wired, no manual step.
- [ ] Fixture tests: Flutter template styles, already-customized styles (skipped with a warning), flavor with and without splash, second run changes nothing.
- [ ] Add the Android splash case to the CI fresh-project job, with and without flavors. Record the Flutter version.
- [ ] Meets the Definition of done for generator tasks in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, writes visible to `--dry-run`, warnings through `Logger.warning`, a case in the CI fresh-project job, CHANGELOG semver note).
- [ ] Sync docs and schema: README.md (section and `Configuration reference` tables), example/example.md, an example yml under example/ (confirm `test/integration/example_configs_test.dart` parses it), the `--init` template, `lib/src/config/known_keys.dart`, the JSON schema, and a CHANGELOG.md entry.
- [ ] Run `make verify`.
## Acceptance
- A fresh `flutter create` project shows the image on the configured color at launch on an emulator, with and without flavors.
- Only one existing user file (`styles.xml`) is edited, by one item.
- Re-running the tool leaves all files unchanged.
- `make verify` passes.
