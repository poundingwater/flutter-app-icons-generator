# 3. Add --dry-run and --strict
**Depends on:** 1, 2.
## Summary
Add `--dry-run` (list files that would change, write nothing) and `--strict` (any warning ends with a non-zero exit, for CI). `--output-dir` is dropped: the tool edits native files in place, so redirecting output leaves a project that does not build, and `--dry-run` covers the need to inspect changes.
## Files
- lib/src/cli/arg_parser.dart
- lib/src/cli/cli_runner.dart
- lib/src/cli/pipeline_runner.dart
- lib/src/cli/counting_logger.dart (from task 2)
- lib/src/cli/dry_run/project_sandbox.dart (from task 1)
- test/cli/arg_parser_test.dart
- test/cli/cli_runner_test.dart
- test/cli/pipeline_runner_test.dart
## Steps
- [x] Decision: no `--output-dir`. Reason recorded in Summary.
- [ ] `--dry-run`: run through the sandbox, print added, modified and removed files grouped by platform, exit 0, and skip the overwrite confirmation prompt.
- [ ] `--strict`: exit non-zero when the `CountingLogger` saw any warning. Unknown-key and deprecation warnings added by later tasks are ordinary `Logger.warning` calls, so they are covered without extra work.
- [ ] `--dry-run --strict` together: report, and exit non-zero on warnings.
- [ ] Update `--help` text.
- [ ] Tests: exit codes, no file changed in dry run, output lists the expected files.
- [ ] Sync docs: README.md (CLI options table, CI usage example), example/example.md, CHANGELOG.md (minor release).
- [ ] Run `make verify`.
## Acceptance
- `--dry-run` writes nothing and lists changes.
- `--strict` exits non-zero on any warning.
- `make verify` passes.
