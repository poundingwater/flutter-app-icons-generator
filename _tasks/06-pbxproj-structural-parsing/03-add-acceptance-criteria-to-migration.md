# 06.03 Add missing sections to the migration task (task 02)

- [ ] Status: not started

## Goal
Make task 02 executable and verifiable.

## Steps
Edit `02-migrate-pbxproj-to-structural-parsing.md`:
1. Add a per-file checklist (one checkbox per migrated file) and a Status line.
2. Add the prerequisite: fixtures from 03.02 and a round-trip test (parse then serialize unmodified input is byte-identical) as the first deliverable.
3. Add a minimal first milestone: a reader that returns the Resources build phase of the `Runner` target. This fixes the wrong-target bug in `macos_asset_catalog_linker.dart` without the full writer.
4. Add acceptance criteria: no `RegExp` in the migrated files, idempotency test green, manual Xcode build of one migrated project.
5. Replace the "multiple weeks" estimate with milestones sized in days.

## Acceptance criteria
- Task 02 has a Status line, per-file checklist, and measurable done conditions.
