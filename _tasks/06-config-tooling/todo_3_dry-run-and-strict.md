# 3. Add dry-run and strict options
**Depends on:** None.

## Summary
Add `--dry-run` (list files that would change) and `--strict` (warnings become errors, useful in CI). `--output-dir` is dropped: the tool edits native files in place, so redirecting output leaves a project that does not build, and `--dry-run` covers the need to inspect changes.

## Files
- lib/src/cli/arg_parser.dart
- lib/src/cli/cli_runner.dart
- lib/src/cli/pipeline_runner.dart
- lib/src/cli/git_status_step.dart
- lib/src/cli/logger.dart
- test/cli/arg_parser_test.dart
- test/cli/pipeline_runner_test.dart

## Steps
- [ ] Dry run needs a write abstraction. Check how platform generators write (direct `File` use) and record the approach, e.g. a recording file system wrapper.
- [ ] `--strict`: route all `warn` calls through the logger and count them. Non-zero exit when strict and count > 0.
- [x] Decision: no `--output-dir`. Reason recorded in Summary.
- [ ] Make `--strict` also turn the unknown-key and deprecation warnings (see 01-config-hardening/todo_3 and 02-splash-cross-platform/todo_2) into errors.
- [ ] Tests for exit codes and for no files written in dry run.
- [ ] Sync docs: update README.md (section plus the `Configuration reference` tables), example/example.md, and add or update an example yml under example/. Confirm `test/integration/example_configs_test.dart` parses it. Add a CHANGELOG.md entry.
- [ ] Run `make verify`.

## Acceptance
- `--dry-run` writes nothing and lists changes.
- `--strict` exits non-zero on any warning.
- `make verify` passes.
