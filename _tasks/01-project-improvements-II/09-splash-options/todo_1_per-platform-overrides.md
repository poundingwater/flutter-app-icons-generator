# 1. Per-platform splash overrides
**Depends on:** 06-splash-android/todo_4, 07-splash-ios/todo_3.
## Summary
Mirror `icon.<platform>` so users can set `splash.ios.image`, `splash.android.background_color` and so on. Only Android, iOS and web can be overridden, because the other platforms have no splash.
## Files
- lib/src/config/models/splash/splash_platform_override.dart (new)
- lib/src/config/models/splash/splash_config.dart (moved)
- lib/src/config/yaml_splash_section_parser.dart (created or moved by an earlier task)
- lib/src/config/models/platform_icon_config.dart (reference for shape)
- lib/src/config/config_resolver.dart
- lib/src/config/validation/splash_validator.dart (created or moved by an earlier task)
- lib/src/config/config_printer.dart
- lib/src/config/known_keys.dart (created or moved by an earlier task)
- test/config/config_parser_test.dart
- test/config/config_validator_test.dart
## Steps
- [ ] Add the override model. Decide which fields can be overridden and record them.
- [ ] Resolve through `ConfigResolver` (platform over flavor over top level). Validate override values the same as base values.
- [ ] Tests for the precedence order at every level.
- [ ] Meets the Definition of done for generator tasks in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, writes visible to `--dry-run`, warnings through `Logger.warning`, a case in the CI fresh-project job, CHANGELOG semver note).
- [ ] Sync docs and schema: README.md (section and `Configuration reference` tables), example/example.md, an example yml under example/ (confirm `test/integration/example_configs_test.dart` parses it), the `--init` template, `lib/src/config/known_keys.dart`, the JSON schema, and a CHANGELOG.md entry.
- [ ] Run `make verify`.
## Acceptance
- Override precedence is documented and tested.
- Unknown platform keys produce a clear error.
- `make verify` passes.
