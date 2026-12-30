# 9. Validation matrix and close-out (M5)

**Depends on:** 8

## Summary

Run the validation matrix, build in Xcode, decide on `swift_version_resolver.dart`, and close `07-pbxproj-structural-parsing/todo_3`.

## Files

- lib/src/shared/xcode/swift_version_resolver.dart
- _tasks/07-pbxproj-structural-parsing/migrate-pbxproj-to-structural-parsing.md
- _tasks/07-pbxproj-structural-parsing/todo_3_execute-pbxproj-migration.md
- AGENTS.md (updated through 08-docs/todo_1)

## Steps

- [ ] Run the tool on each row of the migration doc's test matrix (macOS and iOS fresh, flavored, extension, objectVersion < 54).
- [ ] Open one flavored macOS project and one flavored iOS project in Xcode and run `xcodebuild -scheme Runner build` for each, including a flavor scheme. Record the results here (needs a Mac with Xcode, run by the user).
- [ ] Run the tool on at least one project with an app extension and one with CocoaPods, then build both.
- [x] Decide for `swift_version_resolver.dart`: **kept as read-only exception** (no writes), recorded in AGENTS.md section 4E.
- [x] Run `grep -rn RegExp` on the six files listed in the parent todo_3 (plus the cloner and xcconfig updater): no match.
- [x] Tick all done conditions in the migration doc, except the Xcode build and the section 4E wording (08-docs/todo_1).
- [x] Confirm 08-docs/todo_1 updates the AGENTS.md pbxproj policy.
- [ ] Put ✅ at the top of `07-pbxproj-structural-parsing/todo_3_execute-pbxproj-migration.md`.

## Acceptance

- `make verify` passes. Xcode builds succeed on macOS and iOS. All migration doc done conditions are ticked.

## Results

- `make verify`: 437 tests passed, format and analyze clean.
- Fixture coverage (`test/fixtures/variants/`): macOS and iOS default, flavored, with_extension, with_runner_tests, plus `cocoapods_legacy` and `spm_packages`. Verified by tests, not by Xcode.
- **Pending (user, needs Xcode):** `xcodebuild -scheme Runner build` on flavored macOS and iOS projects, one with an app extension, one with CocoaPods.
