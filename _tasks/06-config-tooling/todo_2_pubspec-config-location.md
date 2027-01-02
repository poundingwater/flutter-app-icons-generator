# 2. Support config inside pubspec.yaml
**Depends on:** None.

## Summary
Many tools read config from a top-level key in `pubspec.yaml`. Support `flutter_app_icons_generator:` there as an alternative to the separate file.

## Files
- lib/src/cli/load_config_step.dart
- lib/src/config/yaml_config_parser.dart
- lib/src/cli/arg_parser.dart
- lib/src/cli/asset_detector.dart
- test/cli/cli_runner_test.dart

## Steps
- [ ] Define precedence: `--config` flag, then `flutter_app_icons_generator.yml`, then `pubspec.yaml`. Error when both file and pubspec key exist, unless `--config` is given.
- [ ] Reuse the existing parser by passing the sub-map. Make paths still resolve against the project root.
- [ ] Tests for each precedence case.
- [ ] Sync docs: update README.md (section plus the `Configuration reference` tables), example/example.md, and add or update an example yml under example/. Confirm `test/integration/example_configs_test.dart` parses it. Add a CHANGELOG.md entry.
- [ ] Run `make verify`.

## Acceptance
- All three locations work and conflicts produce a clear error.
- Error messages name the file they came from.
- `make verify` passes.
