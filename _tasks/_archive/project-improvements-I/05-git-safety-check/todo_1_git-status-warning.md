✅

# 1. Git status warning before modifying native files

**Depends on:** 03-file-size-refactors/todo_4, 02-tests-and-fixtures/todo_2

## Summary

Users cannot easily undo changes to native files. Git already provides review (`git diff`) and undo (`git checkout`, `git clean`), so the tool warns when native directories have uncommitted changes instead of implementing its own `--dry-run` or `FileWriter` layer.

## Decision

A `FileWriter` abstraction with `--dry-run` was implemented first, then removed. Updaters read, modify and rewrite files, so a dry run could only log "write path" and not show a diff. It also needed every generator to route writes through the writer, and any direct write would silently bypass the preview. The git warning gives most of the safety at about 60 lines.

## Files

- lib/src/cli/git_status_step.dart (new)
- lib/src/cli/arg_parser.dart (`--skip-git-check`)
- lib/src/cli/pipeline_runner.dart
- lib/src/cli/cli_runner.dart
- test/cli/git_status_step_test.dart (new)
- test/cli/arg_parser_test.dart

## Steps

- [x] Add `GitStatusStep`, which runs `git status --porcelain` on `android`, `ios`, `macos`, `linux`, `windows` and `web` when they exist, and warns on uncommitted changes. Treat a missing `git` or a non-repository as "unknown", not an error.
- [x] Add `--skip-git-check` to `arg_parser.dart` and pass it to `PipelineRunner`.
- [ ] Document the flag and a "run on a clean git tree" note in README (done in `09-release-readiness/todo_3`).

## Acceptance

- Unit tests cover dirty, clean, unknown and skipped cases.
- `make verify` passes.
