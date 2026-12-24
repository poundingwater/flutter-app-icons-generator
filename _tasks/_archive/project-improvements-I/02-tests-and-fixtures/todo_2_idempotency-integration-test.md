✅
# 2. Idempotency integration test

**Depends on:** 02-tests-and-fixtures/todo_1

## Summary

The tool edits native files in place, so duplicate insertions on a second run are the likeliest user-facing bug. No test covers a second run.

## Files

- test/integration/idempotency_test.dart (new)
- test/integration/pipeline_test.dart (reference for setup)
- lib/src/cli/pipeline_runner.dart

## Steps

- [x] Build a temp project from the fixtures for all 6 platforms, once with flavors and once without.
- [x] Run `PipelineRunner` once and hash every file.
- [x] Run it again and assert all hashes are unchanged.
- [x] For each non-idempotent updater found, fix it and add a regression test beside its updater test.

## Acceptance

- The test passes with and without flavors.
- Every bug found has a regression test.

## Notes
- 16 cases: with/without flavors x Kotlin/Groovy Gradle x 4 pbxproj variants, all 6 platforms.
- Bug found and fixed: `AndroidUpdater.configureProductFlavors` removed the indentation of the line after `productFlavors` on every re-run (both Gradle dialects). Fix in `android_updater.dart`; regression tests in `test/platforms/android_updater_test.dart` ("second call leaves the file unchanged", "keeps indentation of the code after the block").
