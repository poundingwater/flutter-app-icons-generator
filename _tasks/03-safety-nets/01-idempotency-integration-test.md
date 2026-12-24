# 03.01 Idempotency integration test

- [ ] Status: not started

## Goal
Prove that running the tool twice leaves every file unchanged after the first run.

## Why
The tool edits native files in place. Duplicate insertions on re-run are the most likely user-facing bug, and no test covers it.

## Steps
1. In `test/integration/`, add `idempotency_test.dart`.
2. Build a temp Flutter project skeleton (all 6 platforms, with flavors) from fixtures.
3. Run `PipelineRunner` once, snapshot every file (path to bytes hash), run again, compare.
4. Fix any non-idempotent updater found (open a sub-task per fix).

## Acceptance criteria
- Test passes with and without flavors.
- Any bug found has a regression test next to its updater.
