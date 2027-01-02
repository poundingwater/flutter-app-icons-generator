# 1. Apply splash background_color on Android, iOS and macOS
**Depends on:** 01-config-hardening/todo_2, 01-config-hardening/todo_3.

## Summary
`background_color` only affects web. Android, iOS and macOS write an image file and leave launch files alone, so the color is ignored. Make the color work on these platforms and stop describing it as web-only.

## Files
- lib/src/platforms/android/android_splash_generator.dart
- lib/src/platforms/ios/ios_splash_generator.dart
- lib/src/platforms/macos/macos_splash_generator.dart
- lib/src/platforms/android/android_colors_xml_editor.dart
- lib/src/platforms/ios/ios_updater.dart
- lib/src/cli/splash_notice_step.dart
- test/platforms/android_updater_test.dart
- test/platforms/ios_updater_test.dart
- test/platforms/macos_updater_test.dart
- test/fixtures (add launch screen fixtures)

## Steps
- [ ] Android: write a `splash_background` color into `res/values/colors.xml` (use `AndroidColorsXmlEditor`, per flavor under `android/app/src/<flavor>/res/`). Write a `launch_background.xml` layer list with the color and `drawable/splash.png`, and reference it from `LaunchTheme` in `styles.xml`. Idempotent, and leave user-edited files alone with a listed warning.
- [ ] iOS: add a named color set `LaunchBackground` in `Assets.xcassets` and update `LaunchScreen.storyboard` to use it, edited through the XML DOM (`package:xml`), not regex. Record the chosen approach and the storyboard edit rules in this file.
- [ ] macOS: write the color where the chosen launch approach reads it, or record that macOS has no launch screen and document it as not applicable.
- [ ] Remove the 'web only' wording from `SplashNoticeStep`, README and the config template.
- [ ] Fixture-based updater tests for each platform plus an idempotency test (second run changes nothing).
- [ ] Meets the "Definition of done for generator tasks" in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, fresh-project build check, semver and CHANGELOG note). Record the result of the fresh-project build check here.
- [ ] Sync docs: update README.md (section plus the `Configuration reference` tables), example/example.md, and add or update an example yml under example/. Confirm `test/integration/example_configs_test.dart` parses it. Add a CHANGELOG.md entry.
- [ ] Run `make verify`.

## Acceptance
- With `background_color` set, a fresh `flutter create` project shows the color and image at launch on Android and iOS.
- Re-running the tool leaves the files unchanged.
- `make verify` passes.
