# 3. Interim update of root AGENTS.md

**Depends on:** 01-stabilize/todo_1

## Summary

Root `AGENTS.md` is the contract every later task is executed under, but it contradicts the plan. Make only the changes that later phases need. The full sync happens in `08-docs/todo_1`.

## Files

- AGENTS.md

## Steps

- [ ] Add `xml` to the Dependencies list in section 1.
- [ ] Add an interim pbxproj rule: bug fixes in existing patchers are allowed, new regex operations are not.
- [ ] Extend the native file policy to `AndroidManifest.xml` (use `package:xml`).
- [ ] Add: running the tool twice must produce identical files (idempotency); native-file tests use fixtures from `test/fixtures/`; fixture files are exempt from the 200-line limit.
- [ ] Add a note that `_tasks/AGENTS.md` governs task files.
- [ ] Put section D (Testing) before E (Native File Modification Policy), or rename the letters.

## Acceptance

- Every path and command mentioned in the edited sections exists or is created by a named task.
