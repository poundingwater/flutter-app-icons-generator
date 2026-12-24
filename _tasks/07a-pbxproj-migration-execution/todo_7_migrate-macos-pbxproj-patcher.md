# 7. Migrate macOS pbxproj patcher

**Depends on:** 5, 6

## Summary

Rewrite flavor config cloning, xcconfig file references and config list updates in the 374-line patcher. Split it into files under 200 lines.

## Files

- lib/src/platforms/macos/macos_pbxproj_patcher.dart
- lib/src/platforms/macos/macos_pbxproj_config_cloner.dart (new, if needed for the size limit)
- test/platforms/ (existing macOS flavor tests)

## Steps

- [ ] Record current output for each macOS fixture as the baseline.
- [ ] Re-implement cloning of `XCBuildConfiguration` objects per flavor and the `XCConfigurationList` updates with `PbxprojFile`.
- [ ] Add xcconfig `PBXFileReference` entries and group membership through the API.
- [ ] Compare against the baseline. Document any intended difference in this file.
- [ ] No RegExp left. Every file under 200 lines.
- [ ] Tick the box in the migration doc checklist.

## Acceptance

- Existing tests pass without modification. Idempotency passes. `make verify` passes.
