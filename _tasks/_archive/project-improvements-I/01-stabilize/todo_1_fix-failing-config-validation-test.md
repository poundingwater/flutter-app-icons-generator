✅

# 1. Fix failing config validation test

**Depends on:** None.

## Summary

`dart test` has one failing test: `config_parser_test.dart` ("throws ConfigValidationException when neither all_platforms nor foreground provided"). `ConfigValidator.validate` runs only in `pipeline_runner.dart` (line 68, right after `_configParser.parse`), so `YamlConfigParser.parse` returns an invalid config. Decide where validation belongs, then make code and test agree.

## Files

- lib/src/config/yaml_config_parser.dart
- lib/src/config/config_validator.dart
- lib/src/cli/pipeline_runner.dart
- test/config/config_parser_test.dart

## Steps

- [x] Choose and record here (a) validate inside `YamlConfigParser.parse`, so no caller can skip it, or (b) keep validation in the pipeline and change the test to call `ConfigValidator.validate(parser.parse(...))`. The validator's doc comment currently describes the parser as structural checks only and the validator as semantic checks, so option (b) matches the documented design. Option (a) removes a way to misuse the API.
- [x] Confirm nothing between parse and validate in `pipeline_runner.dart` changes the config (CLI overrides, flavor resolution). If something does, choose (b).
- [x] Apply the choice. Keep exactly one call site of `ConfigValidator.validate` in `lib/` for (a), and keep the test's assertion strength.
- [x] Update other parser tests that build intentionally partial configs.
- [x] Run `make verify`.

## Acceptance

- `make verify` passes.
- The decision and its reason are written under this task's Steps.

## Outcome
- Decision: option (b). Validation stays in the pipeline; the test now calls `ConfigValidator.validate(await parser.parse(...))`. Reason: it matches the documented split (parser = structural, validator = semantic), and `pipeline_runner.dart` already has the single `ConfigValidator.validate` call site.
- Nothing between parse and validate in `pipeline_runner.dart` changes the config.
- No other parser test needed changes. `make verify` passes (81 tests).
