✅
# 6. Migrate macOS and iOS updaters

**Depends on:** 4

## Summary

Replace the `ASSETCATALOG_COMPILER_APPICON_NAME` regex edits with `setField` on the correct buildSettings blocks.

## Files

- lib/src/platforms/macos/macos_updater.dart
- lib/src/platforms/ios/ios_updater.dart
- test/platforms/ios_updater_test.dart
- test/platforms/macos_updater_test.dart (add if missing)

## Steps

- [x] Migrate `macos_updater.dart`, scoped to the Runner target's build configurations only.
- [x] Migrate `ios_updater.dart` the same way.
- [x] Existing tests pass without modification. Add a multi-target test that checks RunnerTests and extension settings stay untouched.
- [x] No pbxproj regex left in either file. Both stay under 200 lines.
- [x] Tick the two boxes in the migration doc checklist.

## Acceptance

- Tests and idempotency pass. `make verify` passes.
