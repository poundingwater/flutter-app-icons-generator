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

- [ ] Test argument parsing: defaults, unknown flags, help output, exit code for invalid input.
- [ ] Test `AssetDetector` against a temp project with and without generated assets.
- [ ] Test `CliRunner` with a fake `Logger` and fake factories from `default_factories.dart`: missing config file, invalid config, success.
- [ ] Test `FlavorParser`: valid flavors, duplicate names, invalid identifiers.
- [ ] Test `FlavorDartGenerator` output for one and several flavors, and that a second run does not change the files.

## Acceptance

- Each listed lib file has a test file mirroring its path.
- `make verify` passes.
