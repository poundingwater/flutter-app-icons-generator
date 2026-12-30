✅

# 1. Scope the iOS icon setting to the Runner target
**Depends on:** 07-pbxproj-structural-parsing
## Summary
`IosUpdater.update` replaces every `ASSETCATALOG_COMPILER_APPICON_NAME = <value>;` in `project.pbxproj` with `AppIcon`, in all targets. An extension target with its own icon name loses it. Found while writing `test/platforms/ios_updater_test.dart` (`02-tests-and-fixtures/todo_4`).
## Files
- lib/src/platforms/ios/ios_updater.dart
- test/platforms/ios_updater_test.dart
- test/fixtures/variants/ios/with_extension.pbxproj
## Steps
- [x] Edit the setting only in the build configurations of the `Runner` native target, using the structural pbxproj parser (no new regex on pbxproj).
- [x] Remove the `skip:` from the test "leaves the icon name of an extension target alone".
- [x] Check `MacosUpdater` for the same problem and fix it the same way.
## Acceptance
- The un-skipped test passes.
- `make verify` passes.
