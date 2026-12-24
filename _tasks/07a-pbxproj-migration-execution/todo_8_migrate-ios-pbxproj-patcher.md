# 8. Migrate iOS pbxproj patcher, config cloner and xcconfig reference updater

**Depends on:** 7

## Summary

Apply the macOS patcher approach to the iOS patcher and its two helpers.

## Files

- lib/src/platforms/ios/ios_pbxproj_patcher.dart
- lib/src/platforms/ios/ios_pbxproj_config_cloner.dart
- lib/src/platforms/ios/ios_xcconfig_reference_updater.dart

## Steps

- [ ] Record current output for each iOS fixture as the baseline.
- [ ] Migrate the three files to `PbxprojFile`.
- [ ] Compare against the baseline. Document any intended difference here.
- [ ] RunnerTests and extension targets stay untouched (fixture test).
- [ ] No RegExp left. Every file under 200 lines.
- [ ] Tick the three boxes in the migration doc checklist.

## Acceptance

- Existing tests pass without modification. Idempotency passes. `make verify` passes.
