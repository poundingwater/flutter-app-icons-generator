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

- [ ] Android: Groovy and Kotlin Gradle, with and without flavors; manifest icon attribute added and replaced.
- [ ] iOS: `ASSETCATALOG_COMPILER_APPICON_NAME` per flavor in `project.pbxproj` for the fixture with `RunnerTests` (assert the Runner target is changed, not the test target).
- [ ] Linux: `my_application.cc` icon and window-show patches.
- [ ] Windows: `Runner.rc` icon line.
- [ ] Each test also asserts a second `update` call leaves the file unchanged.

## Acceptance

- Each updater has a test file; all pass on current code.
- Any bug found is recorded in this file and fixed with a regression test, or filed as a new task.
