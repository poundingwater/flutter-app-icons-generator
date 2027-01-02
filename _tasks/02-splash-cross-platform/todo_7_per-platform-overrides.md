# 7. Add per-platform splash overrides
**Depends on:** 3.

## Summary
Mirror `icon.<platform>` so users can set `splash.ios.image`, `splash.android.background_color` and so on.

## Files
- lib/src/config/models/splash_config.dart
- lib/src/config/yaml_section_parsers.dart
- lib/src/config/models/platform_icon_config.dart (reference for shape)
- lib/src/config/config_resolver.dart
- lib/src/config/config_validator.dart
- lib/src/config/config_printer.dart
- test/config/config_parser_test.dart
- test/config/config_validator_test.dart

## Steps
- [ ] Add a platform override model for splash. Decide which fields can be overridden and record them.
- [ ] Resolve through `ConfigResolver` (platform over flavor over top level). Validate override values the same as base values.
- [ ] Add parser, validator and resolver tests for the precedence order.
- [ ] Meets the "Definition of done for generator tasks" in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, fresh-project build check, semver and CHANGELOG note). Record the result of the fresh-project build check here.
- [ ] Sync docs: update README.md (section plus the `Configuration reference` tables), example/example.md, and add or update an example yml under example/. Confirm `test/integration/example_configs_test.dart` parses it. Add a CHANGELOG.md entry.
- [ ] Run `make verify`.

## Acceptance
- Override precedence is documented and tested.
- Unknown platform keys produce a clear error.
- `make verify` passes.
