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
- [ ] Decide for `swift_version_resolver.dart`: migrate, or keep as an exception recorded in AGENTS.md section 4E.
- [ ] Run `grep -rn RegExp` on the six files listed in the parent todo_3 and confirm no match.
- [ ] Tick all done conditions in the migration doc.
- [ ] Confirm 08-docs/todo_1 updates the AGENTS.md pbxproj policy.
- [ ] Put ✅ at the top of `07-pbxproj-structural-parsing/todo_3_execute-pbxproj-migration.md`.

## Acceptance

- `make verify` passes. Xcode builds succeed on macOS and iOS. All migration doc done conditions are ticked.
