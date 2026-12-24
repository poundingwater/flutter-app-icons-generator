# 1. FileWriter interface and --dry-run flag

**Depends on:** 03-file-size-refactors/todo_4, 02-tests-and-fixtures/todo_2

## Summary

Users cannot preview or undo changes to native files. Define a `FileWriter` interface in `core/` (interface first, per root `AGENTS.md`), a disk implementation, a dry-run implementation, and the `--dry-run` CLI flag. Wiring the writer into generators happens in the next two tasks.

## Files

- lib/src/core/file_writer.dart (new, interface)
- lib/src/core/default_file_writer.dart (new)
- lib/src/core/dry_run_file_writer.dart (new)
- lib/src/cli/arg_parser.dart
- lib/src/cli/default_factories.dart
- lib/src/cli/pipeline_runner.dart
- test/core/file_writer_test.dart (new)

## Steps

- [ ] Define `FileWriter` with `writeString`, `writeBytes`, `delete`, `createDirectory`. Keep each method one line of contract.
- [ ] Implement the disk writer and a dry-run writer that logs each planned change and touches nothing.
- [ ] Add `--dry-run` to `arg_parser.dart`; inject the writer through `default_factories.dart` into `PipelineRunner`.
- [ ] Warn (skippable with a flag) when `git status` shows uncommitted changes under native directories. Treat a missing `git` as "unknown", not an error.
- [ ] Document the flag in README (finished in `09-release-readiness/todo_3`).

## Acceptance

- Unit tests cover both writers.
- `make verify` passes.
