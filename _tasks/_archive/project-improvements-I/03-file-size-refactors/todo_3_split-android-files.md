✅

# 3. Split Android updater and icon generator

**Depends on:** 02-tests-and-fixtures/todo_2, 02-tests-and-fixtures/todo_4

## Summary

`android_updater.dart` (315 lines) mixes Groovy Gradle, Kotlin Gradle and manifest handling. `android_icon_generator.dart` (319 lines) mixes legacy, adaptive and XML resource output. Split both without behavior change.

## Files

- lib/src/platforms/android/android_updater.dart
- lib/src/platforms/android/android_icon_generator.dart
- lib/src/platforms/android/android_gradle_groovy_patcher.dart (new)
- lib/src/platforms/android/android_gradle_kts_patcher.dart (new)
- lib/src/platforms/android/android_manifest_updater.dart (new)
- lib/src/platforms/android/android_gradle_utils.dart (new, shared brace-counting and defaultConfig helpers)
- lib/src/platforms/android/android_legacy_icon_writer.dart (new)
- lib/src/platforms/android/android_adaptive_icon_writer.dart (new)
- lib/src/platforms/android/android_resource_writer.dart (new)

## Steps

- [x] Extract the three updater concerns into the new files, moving the manifest regex code unchanged (rewritten in `06-structured-file-hardening/todo_1`).
- [x] Split `android_icon_generator.dart` into legacy mipmap, adaptive icon and resource-writer files.
- [x] Keep `AndroidUpdater` and `AndroidIconGenerator` as thin coordinators with unchanged constructors.

## Acceptance

- All resulting files are under 200 lines.
- Pipeline and idempotency tests pass.
