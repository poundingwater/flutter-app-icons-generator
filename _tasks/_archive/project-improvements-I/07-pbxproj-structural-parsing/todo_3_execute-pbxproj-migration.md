# 3. Execute the pbxproj migration

**Depends on:** 07-pbxproj-structural-parsing/todo_2, 02-tests-and-fixtures/todo_4, 05-git-safety-check/todo_1

## Summary

Carry out the migration specified in `migrate-pbxproj-to-structural-parsing.md` (as updated by `todo_2`), either by adopting the library chosen in `todo_1` or by building the parser. This file only tracks completion; the detailed steps, milestones and per-file checklist live in the migration doc. Its first milestone (reader for the Runner target's Resources phase) fixes the known wrong-target bug in `macos_asset_catalog_linker.dart`.

## Files

- _tasks/07-pbxproj-structural-parsing/migrate-pbxproj-to-structural-parsing.md
- lib/src/shared/xcode/ (new parser files)
- lib/src/platforms/ios/ios_pbxproj_patcher.dart
- lib/src/platforms/ios/ios_updater.dart
- lib/src/platforms/macos/macos_pbxproj_patcher.dart
- lib/src/platforms/macos/macos_updater.dart
- lib/src/platforms/macos/macos_asset_catalog_linker.dart
- lib/src/platforms/macos/macos_legacy_icon_cleaner.dart

## Steps

- [ ] Complete every milestone and per-file checkbox in the migration doc.
- [ ] Round-trip test (unmodified input serializes byte-identical) passes on all pbxproj fixtures.
- [ ] `grep -rn RegExp` on the six files above returns nothing.
- [ ] Idempotency and multi-target fixture tests pass (`RunnerTests` and extension targets are untouched).
- [ ] No migrated file exceeds 200 lines.
- [ ] Open one migrated project in Xcode and build it (feeds `09-release-readiness/todo_4`).
- [ ] Update the `AGENTS.md` pbxproj policy (done in `08-docs/todo_1`).

## Acceptance

- `make verify` passes.
- The migration doc's done conditions are all ticked.
