✅
# 4. Tests for platform updaters

**Depends on:** 02-tests-and-fixtures/todo_1

## Summary

Only macOS and web have platform tests. Android, iOS, Linux and Windows updaters are covered only indirectly by the pipeline test. Add direct tests on fixtures before they are refactored or rewritten.

## Files

- test/platforms/android_updater_test.dart (new)
- test/platforms/ios_updater_test.dart (new)
- test/platforms/linux_updater_test.dart (new)
- test/platforms/windows_updater_test.dart (new)
- lib/src/platforms/android/android_updater.dart
- lib/src/platforms/ios/ios_updater.dart
- lib/src/platforms/linux/linux_updater.dart
- lib/src/platforms/windows/windows_updater.dart

## Steps

- [x] Android: Groovy and Kotlin Gradle, with and without flavors; manifest icon attribute added and replaced.
- [x] iOS: `ASSETCATALOG_COMPILER_APPICON_NAME` per flavor in `project.pbxproj` for the fixture with `RunnerTests` (assert the Runner target is changed, not the test target).
- [x] Linux: `my_application.cc` icon and window-show patches.
- [x] Windows: `Runner.rc` icon line.
- [x] Each test also asserts a second `update` call leaves the file unchanged.

## Acceptance

- Each updater has a test file; all pass on current code.
- Any bug found is recorded in this file and fixed with a regression test, or filed as a new task.

## Notes
- iOS: the per-flavor icon name lives in the flavor xcconfig, not the pbxproj. Tests assert `Debug-dev` etc. are added to the Runner target only (not `RunnerTests`/extension) and the xcconfig carries `AppIcon-dev`.
- Bug fixed: `LinuxUpdater` replaced an existing `gtk_window_set_icon_from_file(GTK_WINDOW(window), ...)` call only up to the first `)`, leaving `, "old.png", nullptr)` in the C source. Regression test: "replaces an existing icon call with a different file".
- Bug filed: `IosUpdater.update` overwrites `ASSETCATALOG_COMPILER_APPICON_NAME` in every target, including extensions. Skipped test in `ios_updater_test.dart`; task in `_tasks/10-bugs-found-by-tests/todo_1_scope-icon-setting-to-runner-target.md`.
