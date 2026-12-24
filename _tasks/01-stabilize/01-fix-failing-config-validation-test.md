# 01.01 Fix failing config validation test

- [ ] Status: not started

## Goal
`dart test` passes.

## Why
`test/config/config_parser_test.dart` ("throws ConfigValidationException when neither all_platforms nor foreground provided") fails. `ConfigValidator.validate` is only called from `pipeline_runner.dart:68`, not from `YamlConfigParser.parse`, so the parser returns an invalid config.

## Steps
1. Decide: call `ConfigValidator.validate(config)` at the end of `YamlConfigParser.parse` (preferred: no caller can skip it), then remove the call in `pipeline_runner.dart`.
2. Check other parser tests that intentionally build partial configs; adjust them if they now throw.
3. Keep the test; do not weaken its assertion.

## Acceptance criteria
- `make verify` passes.
- `ConfigValidator` is called in exactly one place.
