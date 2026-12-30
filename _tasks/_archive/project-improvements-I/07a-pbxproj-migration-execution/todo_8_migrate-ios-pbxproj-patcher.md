✅
# 8. Migrate iOS pbxproj patcher, config cloner and xcconfig reference updater

**Depends on:** 7

## Summary

Apply the macOS patcher approach to the iOS patcher and its two helpers.

## Files

- lib/src/platforms/ios/ios_pbxproj_patcher.dart
- lib/src/platforms/ios/ios_pbxproj_config_cloner.dart
- lib/src/platforms/ios/ios_xcconfig_reference_updater.dart

## Steps

- [x] Record current output for each iOS fixture as the baseline.
- [x] Migrate the three files to `PbxprojFile`.
- [x] Compare against the baseline. Document any intended difference here.
- [x] RunnerTests and extension targets stay untouched (fixture test).
- [x] No RegExp left. Every file under 200 lines.
- [x] Tick the three boxes in the migration doc checklist.

## Acceptance

- Existing tests pass without modification. Idempotency passes. `make verify` passes.

## Result

Baseline: patched output of the 4 iOS fixtures (`default`, `with_runner_tests`, `with_extension`, `flavored`) with flavors `dev` and `prod`, before and after. `flavored` is byte-identical. Object IDs are unchanged. No `RegExp` is left. The patcher is 66 lines, the cloner 120, the reference updater 37. `IosFlavorIds` gained `project`, `target` and `xcconfigRef` lookups by mode. New test: `test/platforms/ios_pbxproj_patcher_test.dart` (RunnerTests and extension targets stay untouched).

Intended differences (same as macOS, see todo 7):
- New `PBXFileReference` entries go at the end of their section, in flavor order, not the top.
- Cloned `XCBuildConfiguration` blocks have no blank line before them.
- Entries added to `buildConfigurations` use the indentation of their siblings. The old code wrote one tab less.
- For an existing flavor, the xcconfig `PBXFileReference` header comment is left as is. Xcode rewrites it on save.
