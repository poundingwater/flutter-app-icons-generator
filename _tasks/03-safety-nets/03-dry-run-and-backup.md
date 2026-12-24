# 03.03 `--dry-run` flag and pre-write backup

- [ ] Status: not started

## Goal
Users can preview changes and recover from a bad run.

## Steps
1. Add `--dry-run` to `cli/arg_parser.dart`. Update `config_model.dart`/parser/validator only if the flag is also allowed in YAML (CLI-only is fine).
2. Introduce a file-writer abstraction in `core/` (interface first, per `AGENTS.md`): `write`, `delete`. Default impl writes to disk; dry-run impl records and logs the planned change.
3. Inject it through the factories in `cli/default_factories.dart` and use it in updaters, starting with the ones that edit native files.
4. Warn when the git working tree has uncommitted changes in native directories (read-only `git status` check, skippable).

## Acceptance criteria
- `--dry-run` leaves the file system byte-identical (asserted in an integration test).
- Output lists each file that would change.
