✅
# 7. Migrate macOS pbxproj patcher

**Depends on:** 5, 6

## Summary

Rewrite flavor config cloning, xcconfig file references and config list updates in the 374-line patcher. Split it into files under 200 lines.

## Files

- lib/src/platforms/macos/macos_pbxproj_patcher.dart
- lib/src/platforms/macos/macos_pbxproj_config_cloner.dart (new)
- lib/src/platforms/macos/macos_flavor_ids.dart (new)
- lib/src/shared/xcode/pbxproj_field_mutator.dart (`setField` replaces the old comment when the value is a `PbxRef`)
- test/platforms/macos_pbxproj_patcher_test.dart (new)
- test/platforms/ (existing macOS flavor tests)

## Steps

- [x] Record current output for each macOS fixture as the baseline.
- [x] Re-implement cloning of `XCBuildConfiguration` objects per flavor and the `XCConfigurationList` updates with `PbxprojFile`.
- [x] Add xcconfig `PBXFileReference` entries and group membership through the API.
- [x] Compare against the baseline. Document any intended difference in this file.
- [x] No RegExp left. Every file under 200 lines.
- [x] Tick the box in the migration doc checklist.

## Acceptance

- Existing tests pass without modification. Idempotency passes. `make verify` passes.

## Result

Baseline: patched output of all 5 macOS fixtures (`default`, `with_runner_tests`, `with_extension`, `flavored`, `spm_packages`) with flavors `dev` and `prod`, before and after. The `flavored` fixture is byte-identical. The other four differ only as listed. The patcher is 106 lines, the cloner 120, the IDs 38, with no `RegExp`. Object IDs are unchanged.

Intended differences:

- New `PBXFileReference` entries go at the end of their section, not the top.
- Cloned `XCBuildConfiguration` blocks have no blank line before them.
- Entries added to `buildConfigurations` use the indentation of their siblings. The old code wrote one tab less.
- New xcconfig references are also listed in the `Flutter` group (`path = Flutter`) when that group exists.
- For an existing flavor, the xcconfig `PBXFileReference` gets the new `name` and `path`. Its header comment (`ID /* old name */ =`) is left as is. Xcode rewrites it on save.
