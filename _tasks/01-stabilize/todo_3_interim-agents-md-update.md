✅

# 3. Interim update of root AGENTS.md

**Depends on:** 01-stabilize/todo_1

## Summary

Root `AGENTS.md` is the contract every later task is executed under, but it contradicts the plan. Make only the changes that later phases need. The full sync happens in `08-docs/todo_1`.

## Files

- AGENTS.md

## Steps

- [x] Add `xml` to the Dependencies list in section 1.
- [x] Add an interim pbxproj rule: bug fixes in existing patchers are allowed, new regex operations are not.
- [x] Extend the native file policy to `AndroidManifest.xml` (use `package:xml`).
- [x] Add: running the tool twice must produce identical files (idempotency); native-file tests use fixtures from `test/fixtures/`; fixture files are exempt from the 200-line limit.
- [x] Add a note that `_tasks/AGENTS.md` governs task files.
- [x] Put section D (Testing) before E (Native File Modification Policy), or rename the letters.

## Acceptance

- Every path and command mentioned in the edited sections exists or is created by a named task.

## Outcome
- `AGENTS.md` updated: `xml` dependency, interim pbxproj rule, Android manifest rule, idempotency and fixtures rules, `_tasks/AGENTS.md` note, section D moved before E. `test/fixtures/` is created by `02-tests-and-fixtures`. SDK line updated to ^3.11.0.
