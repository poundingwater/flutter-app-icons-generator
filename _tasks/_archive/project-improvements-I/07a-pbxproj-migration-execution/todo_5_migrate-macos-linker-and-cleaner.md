✅

# 5. Migrate macOS asset catalog linker and legacy icon cleaner

**Depends on:** 4

## Summary

Replace remaining regex use in the two simplest macOS files with `PbxprojFile`.

## Files

- lib/src/platforms/macos/macos_asset_catalog_linker.dart
- lib/src/platforms/macos/macos_legacy_icon_cleaner.dart
- test/platforms/macos_asset_catalog_linker_test.dart
- test/platforms/macos_legacy_icon_cleaner_test.dart

## Steps

- [x] Migrate the linker fully to `PbxprojFile` (add build file, add to Runner Resources phase).
- [x] Migrate the cleaner (remove `.icns` file references, build files and phase entries).
- [x] Existing tests pass. Decision: the fixtures were bare section fragments that the strict parser rejects, so the tests now wrap them in a `_wrap` helper (valid root dict). Assertions are unchanged. The cleaner fixture's Resources phase also became a real object.
- [x] `grep -n RegExp` on both files finds nothing for pbxproj handling.
- [x] Both files stay under 200 lines.
- [x] Tick the two boxes in the migration doc checklist.

## Acceptance

- Tests and idempotency pass. `make verify` passes.
