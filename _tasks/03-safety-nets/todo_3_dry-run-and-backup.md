# 3. --dry-run flag and write abstraction

**Depends on:** 03-safety-nets/todo_1

## Summary

Users cannot preview or undo changes to native files. Add `--dry-run` and a git-dirty warning, via a file-writer interface in `core/` (interface first, per root `AGENTS.md`).

## Files

- lib/src/cli/arg_parser.dart
- lib/src/cli/default_factories.dart
- lib/src/core/file_writer.dart (new, interface)
- lib/src/core/default_file_writer.dart (new)
- lib/src/core/dry_run_file_writer.dart (new)
- lib/src/platforms/*/*_updater.dart

## Steps

- [ ] Define `FileWriter` (`write`, `delete`) in `core/`.
- [ ] Implement the disk writer and a dry-run writer that logs each planned change and touches nothing.
- [ ] Add `--dry-run` to `arg_parser.dart` and inject the writer through `default_factories.dart`.
- [ ] Route updaters' native-file writes through `FileWriter`, one platform per commit.
- [ ] Warn (skippable) when `git status` shows uncommitted changes under native directories.

## Acceptance

- Integration test asserts a `--dry-run` run leaves the file system byte-identical.
- Output lists each file that would change.
