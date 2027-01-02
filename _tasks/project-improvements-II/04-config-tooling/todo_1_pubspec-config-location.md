# 1. Support config inside pubspec.yaml
**Depends on:** None.
## Summary
Many tools read config from a top-level key in `pubspec.yaml`. Support `flutter_app_icons_generator:` there as an alternative to the separate file.
## Files
- lib/src/cli/load_config_step.dart
- lib/src/config/yaml_config_parser.dart
- lib/src/cli/arg_parser.dart
- lib/src/cli/asset_detector.dart
- lib/src/config/config_printer.dart (`--init` wording)
- test/cli/cli_runner_test.dart
- test/cli/asset_detector_test.dart
## Steps
- [ ] Define precedence: `--config` flag (new), then `flutter_app_icons_generator.yml`, then the `flutter_app_icons_generator:` key in `pubspec.yaml`. Error when both the file and the pubspec key exist, unless `--config` is given.
- [ ] Reuse the existing parser by passing the sub-map. Paths still resolve against the project root, and error messages name the file they came from and use the same field paths.
- [ ] Preserve YAML line numbers in errors where the parser exposes them, and record when it does not.
- [ ] Tests for each precedence case, and for a pubspec without the key.
- [ ] Sync docs: README.md (config location section), example/example.md, an example pubspec snippet under example/, CHANGELOG.md entry (minor).
- [ ] Run `make verify`.
## Acceptance
- All three locations work and conflicts produce a clear error.
- Error messages name the file they came from.
- `make verify` passes.
