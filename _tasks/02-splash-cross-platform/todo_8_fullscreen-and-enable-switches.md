# 8. Add fullscreen option and enable/disable switches
**Depends on:** 1.

## Summary
Add `splash.fullscreen` (hide the status bar during splash), `splash.enabled: false`, and CLI flags `--no-splash`, `--splash-only`, `--icons-only` so users can run one half of the tool.

## Files
- lib/src/config/models/splash_config.dart
- lib/src/config/yaml_section_parsers.dart
- lib/src/cli/arg_parser.dart
- lib/src/cli/cli_runner.dart
- lib/src/cli/generate_assets_step.dart
- lib/src/cli/splash_notice_step.dart
- test/cli/arg_parser_test.dart
- test/cli/cli_runner_test.dart

## Steps
- [ ] Define conflicts: `--splash-only` with `--icons-only` is an error. `--no-splash` overrides `enabled: true`.
- [ ] Android: set `android:windowFullscreen` in the launch theme. iOS: set `UIStatusBarHidden` handling in the storyboard or document the Info.plist change needed.
- [ ] Wire flags through `arg_parser.dart` and `generate_assets_step.dart`. Update `--help` text.
- [ ] Tests for each flag combination.
- [ ] Meets the "Definition of done for generator tasks" in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, fresh-project build check, semver and CHANGELOG note). Record the result of the fresh-project build check here.
- [ ] Sync docs: update README.md (section plus the `Configuration reference` tables), example/example.md, and add or update an example yml under example/. Confirm `test/integration/example_configs_test.dart` parses it. Add a CHANGELOG.md entry.
- [ ] Run `make verify`.

## Acceptance
- Each flag combination behaves as documented.
- `--splash-only` does not touch icon files.
- `make verify` passes.
