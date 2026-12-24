# 1. Fix failing config validation test

**Depends on:** None.

## Summary

`dart test` has one failing test: `ConfigValidator.validate` runs only in `pipeline_runner.dart`, so `YamlConfigParser.parse` returns an invalid config. Validate inside the parser so no caller can skip it.

## Files

- lib/src/config/yaml_config_parser.dart
- lib/src/cli/pipeline_runner.dart
- test/config/config_parser_test.dart

## Steps

- [ ] Call `ConfigValidator.validate(config)` at the end of `YamlConfigParser.parse`.
- [ ] Remove the call at `pipeline_runner.dart:68`.
- [ ] Run `dart test`; adjust other parser tests that build intentionally partial configs.
- [ ] Do not weaken the failing test's assertion.
- [ ] Run `make verify`.

## Acceptance

- `make verify` passes.
- `ConfigValidator.validate` has exactly one call site in `lib/`.
