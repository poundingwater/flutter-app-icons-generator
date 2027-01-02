# 4. splash.enabled and the --no-splash, --splash-only, --icons-only flags
**Depends on:** 02-cli-foundation/todo_3.
## Summary
Let users run one half of the tool: `splash.enabled: false` in config, and CLI flags `--no-splash`, `--splash-only`, `--icons-only`.
## Files
- lib/src/config/models/splash/splash_config.dart (moved)
- lib/src/config/yaml_splash_section_parser.dart (created or moved by an earlier task)
- lib/src/config/known_keys.dart (created or moved by an earlier task)
- lib/src/cli/arg_parser.dart
- lib/src/cli/cli_runner.dart
- lib/src/cli/generate_assets_step.dart
- lib/src/cli/splash_notice_step.dart
- test/cli/arg_parser_test.dart
- test/cli/cli_runner_test.dart
## Steps
- [ ] Conflicts: `--splash-only` with `--icons-only` is an error. `--no-splash` overrides `enabled: true`.
- [ ] `--splash-only` must not touch icon files and must not clean icon assets in `asset_cleaner.dart`. Test that with `--dry-run`.
- [ ] Wire flags through `arg_parser.dart` and `generate_assets_step.dart`. Update `--help`.
- [ ] Tests for each flag combination.
- [ ] Meets the Definition of done for generator tasks in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, writes visible to `--dry-run`, warnings through `Logger.warning`, a case in the CI fresh-project job, CHANGELOG semver note).
- [ ] Sync docs and schema: README.md (section and `Configuration reference` tables), example/example.md, an example yml under example/ (confirm `test/integration/example_configs_test.dart` parses it), the `--init` template, `lib/src/config/known_keys.dart`, the JSON schema, and a CHANGELOG.md entry.
- [ ] Run `make verify`.
## Acceptance
- Each flag combination behaves as documented.
- `--splash-only` does not touch icon files.
- `make verify` passes.
