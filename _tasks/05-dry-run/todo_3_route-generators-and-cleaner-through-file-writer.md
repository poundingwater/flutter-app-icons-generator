# 3. Route generators, cleaner and scaffolding through FileWriter

**Depends on:** 05-dry-run/todo_2

## Summary

Icon and splash generators write PNGs and XML, `AssetCleaner` deletes files, and flavor scaffolding writes Dart, xcconfig, scheme and `launch.json` files. Without this task `--dry-run` still changes the disk.

## Files

- lib/src/core/asset_cleaner.dart
- lib/src/platforms/*/*_icon_generator.dart
- lib/src/platforms/*/*_splash_generator.dart
- lib/src/platforms/ios/ios_scheme_generator.dart
- lib/src/platforms/ios/ios_xcconfig_generator.dart
- lib/src/platforms/macos/macos_scheme_generator.dart
- lib/src/platforms/macos/macos_xcconfig_generator.dart
- lib/src/platforms/macos/macos_legacy_icon_cleaner.dart
- lib/src/flavors/flavor_dart_generator.dart
- lib/src/shared/launch_json_generator.dart

## Steps

- [ ] Inject `FileWriter` into each class and replace direct file writes and deletes.
- [ ] Run the same grep as in `todo_2` over `lib/` and list any remaining direct writes with a reason for each (for example the temp files in tests only).
- [ ] The existing-assets prompt in `PipelineRunner` must not ask for confirmation in dry-run mode.
- [ ] Add an integration test: a full dry run on the fixture project changes no file, and the logged planned changes equal the files a real run changes.

## Acceptance

- `find <project> -type f | xargs shasum` is identical before and after a dry run.
- `make verify` passes.
