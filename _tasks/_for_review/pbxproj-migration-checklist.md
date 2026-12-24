# pbxproj migration: what to do when the tasks are finished

Source: `07-pbxproj-structural-parsing/migrate-pbxproj-to-structural-parsing.md` and `07a-pbxproj-migration-execution/`.

## Order

- Run `07a-pbxproj-migration-execution/` (todo_1 to todo_9) before `08-docs/todo_1` and `09-release-readiness/todo_4`.
- After `07a`, put ✅ at the top of `07-pbxproj-structural-parsing/todo_3_execute-pbxproj-migration.md`.
- Then do `08-docs/todo_1`, `09-release-readiness/todo_4`, `09-release-readiness/todo_6`.

## Check before closing

- [x] Real-world pbxproj fixtures sourced with a suitable license (CocoaPods, Swift Package Manager, older `objectVersion`, extensions). Needed in 07a/todo_2.
- [x] Parse failures fail closed with a typed exception (07a/todo_2).
- [x] `save()` re-parses its output and replaces the file by atomic rename (07a/todo_4).
- [x] `glados` property tests: round-trip identity, mutation idempotency (07a/todo_4).
- [ ] You ran `xcodebuild -scheme Runner build` on flavored macOS and iOS projects, plus an extension project and a CocoaPods project (07a/todo_9).
- [ ] `10-bugs-found-by-tests/todo_1` checked for overlap with 07a/todo_6 and todo_7.
- [x] Decision on `swift_version_resolver.dart` (kept as a read-only exception, recorded in AGENTS.md section 4E).
- [ ] `AGENTS.md` pbxproj policy updated through `08-docs/todo_1`.
- [ ] `make verify` passes.

## Open (from 07a/todo_9)
- [ ] Xcode builds by the user (see above): `todo_9` has the list. Record results in `07a/todo_9`.
- [ ] Put ✅ on `07-pbxproj-structural-parsing/todo_3_execute-pbxproj-migration.md` after the builds pass.
- [ ] Tick the migration doc's two open done conditions: Xcode build, and AGENTS.md section 4E wording (`08-docs/todo_1`).
- [ ] Put ✅ on `07a-pbxproj-migration-execution/todo_9_validation-and-close-out.md`.
