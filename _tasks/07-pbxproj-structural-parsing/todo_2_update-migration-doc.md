✅
# 2. Add missing sections to the migration doc

**Depends on:** 07-pbxproj-structural-parsing/todo_1

## Summary

`migrate-pbxproj-to-structural-parsing.md` has no status, checklist or done conditions. Make it executable and verifiable.

## Files

- _tasks/07-pbxproj-structural-parsing/migrate-pbxproj-to-structural-parsing.md

## Steps

- [x] Add a per-file checklist, one box per migrated file.
- [x] Add the prerequisites: fixtures from `02-tests-and-fixtures/todo_1` and a round-trip test (unmodified input serializes byte-identical) as the first deliverable.
- [x] Add a first milestone: a reader that returns the Resources build phase of the `Runner` target. It fixes the wrong-target bug in `macos_asset_catalog_linker.dart` before the full writer exists.
- [x] Add done conditions: no `RegExp` in migrated files, idempotency test green, one migrated project builds in Xcode.
- [x] Replace "multiple weeks" with milestones estimated in days.
- [x] Adjust scope to the decision from `todo_1`.

## Acceptance

- The migration doc has a checklist, milestones and measurable done conditions.
