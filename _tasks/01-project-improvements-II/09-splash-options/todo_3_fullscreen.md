# 3. Fullscreen splash
**Depends on:** 06-splash-android/todo_1, 07-splash-ios/todo_1.
## Summary
Add `splash.fullscreen` to hide the status bar while the splash shows.
## Files
- lib/src/config/models/splash/splash_config.dart (moved)
- lib/src/config/yaml_splash_section_parser.dart (created or moved by an earlier task)
- lib/src/config/known_keys.dart (created or moved by an earlier task)
- lib/src/platforms/android/splash/android_launch_theme_editor.dart (from 06-splash-android/todo_1)
- lib/src/platforms/ios/splash/ios_launch_storyboard_editor.dart (from 07-splash-ios/todo_1)
- test/platforms/android/android_splash_test.dart (created or moved by an earlier task)
- test/platforms/ios/ios_splash_test.dart (created or moved by an earlier task)
## Steps
- [ ] Android: `android:windowFullscreen` in `LaunchTheme` (`values/styles.xml`) for Android below 12, and in the tool-owned `values-v31/faig_launch_theme.xml` for 12+. The first is a second item added in the same minimal edit as 06-splash-android/todo_1, and is skipped with a warning when the file was customized. Record the decision.
- [ ] iOS: find out how to hide the status bar for the launch view controller in the storyboard (verify the attribute against a real project). If the storyboard cannot do it, document the `Info.plist` change instead of editing the file.
- [ ] Meets the Definition of done for generator tasks in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, writes visible to `--dry-run`, warnings through `Logger.warning`, a case in the CI fresh-project job, CHANGELOG semver note).
- [ ] Sync docs and schema: README.md (section and `Configuration reference` tables), example/example.md, an example yml under example/ (confirm `test/integration/example_configs_test.dart` parses it), the `--init` template, `lib/src/config/known_keys.dart`, the JSON schema, and a CHANGELOG.md entry.
- [ ] Run `make verify`.
## Acceptance
- `fullscreen: true` hides the status bar at launch on Android and iOS, or the limit is documented.
- `make verify` passes.
