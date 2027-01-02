# 6. Generate density-specific splash images
**Depends on:** 1.

## Summary
One 1024 px file is used everywhere. Generate `mdpi` to `xxxhdpi` for Android and `@1x/@2x/@3x` for iOS from the single source, using the existing density logic for icons.

## Files
- lib/src/platforms/android/android_splash_generator.dart
- lib/src/platforms/ios/ios_splash_generator.dart
- lib/src/core/default_image_processor.dart
- lib/src/platforms/android/android_resource_writer.dart
- test/property/android_density_test.dart
- test/platforms/android_updater_test.dart
- test/platforms/ios_updater_test.dart

## Steps
- [ ] Reuse the Android density table from the icon writer instead of adding a new one. Record where it lives.
- [ ] Write `drawable-<density>/splash.png` and remove the unsuffixed `drawable/splash.png` that the tool wrote before (clean via `asset_cleaner.dart`).
- [ ] iOS: write `LaunchImage.png`, `@2x`, `@3x` and update `Contents.json`.
- [ ] Property test: each output is no larger than the source and keeps the aspect ratio.
- [ ] Meets the "Definition of done for generator tasks" in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, fresh-project build check, semver and CHANGELOG note). Record the result of the fresh-project build check here.
- [ ] Sync docs: update README.md (section plus the `Configuration reference` tables), example/example.md, and add or update an example yml under example/. Confirm `test/integration/example_configs_test.dart` parses it. Add a CHANGELOG.md entry.
- [ ] Run `make verify`.

## Acceptance
- Android and iOS get all densities.
- Old single-file outputs are cleaned up on re-run.
- `make verify` passes.
