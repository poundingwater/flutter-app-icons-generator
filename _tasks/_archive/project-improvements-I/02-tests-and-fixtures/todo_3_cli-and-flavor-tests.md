✅
# 3. Tests for the CLI and flavor layers

**Depends on:** 02-tests-and-fixtures/todo_1

## Summary

`test/` has no directories for `cli/` or `flavors/`. These layers get refactored in `03-file-size-refactors`, so they need tests first.

## Files

- test/cli/arg_parser_test.dart (new)
- test/cli/asset_detector_test.dart (new)
- test/cli/cli_runner_test.dart (new)
- test/flavors/flavor_parser_test.dart (new)
- test/flavors/flavor_dart_generator_test.dart (new)
- lib/src/cli/arg_parser.dart
- lib/src/cli/asset_detector.dart
- lib/src/cli/cli_runner.dart
- lib/src/flavors/flavor_parser.dart
- lib/src/flavors/flavor_dart_generator.dart

## Steps

- [x] Test argument parsing: defaults, unknown flags, help output, exit code for invalid input.
- [x] Test `AssetDetector` against a temp project with and without generated assets.
- [x] Test `CliRunner` with a fake `Logger` and fake factories from `default_factories.dart`: missing config file, invalid config, success.
- [x] Test `FlavorParser`: valid flavors, duplicate names, invalid identifiers.
- [x] Test `FlavorDartGenerator` output for one and several flavors, and that a second run does not change the files.

## Acceptance

- Each listed lib file has a test file mirroring its path.
- `make verify` passes.

## Notes
- `CliRunner` builds its own `ConsoleLogger`, so a fake `Logger` is used against `PipelineRunner` directly (`test/cli/pipeline_runner_test.dart`); `CliRunner` is tested through exit codes with fake generators and updaters (`test/helpers/pipeline_fakes.dart`).
- Findings filed in `_tasks/10-bugs-found-by-tests/`: flavor names are not validated (todo_2, skipped tests), `PipelineRunner` downcasts updaters (todo_3), `flavors.dart` is not updated for a new flavor (todo_4).
- Duplicate flavor names are rejected by the YAML loader, tested through `YamlConfigParser`.
