# 2. Route platform updaters through FileWriter

**Depends on:** 05-dry-run/todo_1

## Summary

Updaters edit native files (`AndroidManifest.xml`, Gradle, `project.pbxproj`, `Podfile`, `Runner.rc`, `my_application.cc`, `index.html`). Send their writes through `FileWriter` so `--dry-run` skips them. Do one platform per commit.

## Files

- lib/src/platforms/android/android_updater.dart (and the files extracted in `03-file-size-refactors/todo_3`)
- lib/src/platforms/ios/ios_updater.dart
- lib/src/platforms/ios/ios_pbxproj_patcher.dart
- lib/src/platforms/macos/macos_updater.dart
- lib/src/platforms/macos/macos_pbxproj_patcher.dart
- lib/src/platforms/linux/linux_updater.dart
- lib/src/platforms/windows/windows_updater.dart
- lib/src/platforms/web/web_updater.dart
- lib/src/shared/podfile/podfile_flavor_patcher.dart
- lib/src/core/platform_updater.dart

## Steps

- [ ] Pass a `FileWriter` to each updater through its constructor and the factories in `default_factories.dart`. Do not change `PlatformUpdater.update`'s signature.
- [ ] Replace each direct `File(...).writeAsString` and `delete` with the writer.
- [ ] Run `grep -rn "writeAsString\|writeAsBytes\|\.deleteSync\|\.delete(" lib/src/platforms/*/*_updater.dart lib/src/shared lib/src/platforms/*/*patcher.dart` and confirm no direct writes remain.
- [ ] Extend the idempotency test to also run the pipeline with `--dry-run` and assert every file hash is unchanged.

## Acceptance

- A dry run leaves updater-owned files byte-identical.
- `make verify` passes.
