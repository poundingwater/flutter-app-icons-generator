# 2. Wire the splash image into native launch screens
**Depends on:** 1.

## Summary
Today the tool writes image files that nothing references (except on web). Finish the job so the splash shows without manual edits. Linux and Windows have no native splash in Flutter, so the tool stops writing unused files there (deprecate first, then remove).

## Files
- lib/src/platforms/android/android_splash_generator.dart
- lib/src/platforms/ios/ios_splash_generator.dart
- lib/src/platforms/linux/linux_splash_generator.dart
- lib/src/platforms/windows/windows_splash_generator.dart
- lib/src/platforms/linux/linux_updater.dart
- lib/src/platforms/windows/windows_updater.dart
- lib/src/cli/splash_notice_step.dart
- test/platforms/linux_updater_test.dart
- test/platforms/windows_updater_test.dart

## Steps
- [ ] Android: reference `@drawable/splash` from `launch_background.xml` (done with task 1); verify `LaunchTheme` and `NormalTheme` chain in `styles.xml` and `values-v31`.
- [ ] iOS: point the storyboard image view at the `LaunchImage` image set with centered content mode and constraints.
- [x] Decision for Linux and Windows: Flutter has no native splash there, so a written `splash.png` that nothing reads looks like support but is not. Step 1 (minor release): keep the output, print a deprecation warning naming the platform, and add a CHANGELOG.md note. Step 2 (next major release): delete `linux_splash_generator.dart` and `windows_splash_generator.dart`, clean up previously written files through `asset_cleaner.dart`, and report "splash not supported on this platform" in `SplashNoticeStep`.
- [ ] Implement step 1 of the decision above. Track step 2 as a separate task for the next major release.
- [ ] Keep the `experimental` label on splash until Android and iOS are verified on a device or emulator. Remove it per platform, not all at once.
- [ ] Update `SplashNoticeStep` to report per-platform status (wired, file only, not supported) instead of one generic reminder.
- [ ] Update `test/cli/splash_notice_step_test.dart` for the new output.
- [ ] Real-project check: on a fresh `flutter create` project (current stable Flutter), with and without flavors, run the tool, then build Android and iOS and launch on an emulator or simulator. Record the Flutter version and result here.
- [ ] User edits: when `styles.xml`, `launch_background.xml` or `LaunchScreen.storyboard` differ from what the tool would generate, skip the file and list it in a warning, as `lib/flavors.dart` handling does.
- [ ] Meets the "Definition of done for generator tasks" in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, fresh-project build check, semver and CHANGELOG note). Record the result of the fresh-project build check here.
- [ ] Sync docs: update README.md (section plus the `Configuration reference` tables), example/example.md, and add or update an example yml under example/. Confirm `test/integration/example_configs_test.dart` parses it. Add a CHANGELOG.md entry.
- [ ] Run `make verify`.

## Acceptance
- Android and iOS show the splash with no manual step.
- The notice tells the user exactly which platforms need manual work.
- `make verify` passes.
