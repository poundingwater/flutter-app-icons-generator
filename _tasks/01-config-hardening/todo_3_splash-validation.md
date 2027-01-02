# 3. Validate the splash config
**Depends on:** 2.

## Summary
`ConfigValidator` checks icon sources and padding only. Splash is checked in `ValidateSourcesStep` for file existence and in `YamlSectionParsers` for `image` being present. Add semantic checks so errors appear with the others, before any file is written.

## Files
- lib/src/config/config_validator.dart
- lib/src/config/yaml_section_parsers.dart
- lib/src/cli/validate_sources_step.dart
- lib/src/shared/constants.dart
- test/config/config_validator_test.dart
- test/config/config_parser_test.dart

## Steps
- [ ] Validate `splash.image` and `flavors.<name>.splash.image`: type is string, extension is png/jpg/jpeg, path stays inside the project (reuse `source_path_guard.dart`).
- [ ] Validate `background_color` with `ColorParser` (task 2) at top level and per flavor.
- [ ] Check image dimensions against the README minimum (1024×1024) and the 50 MiB / 8192 px maximum. Reuse the limits used for icons (see `test/core/image_limits_test.dart`).
- [ ] Report unknown keys under `splash` with a list of allowed keys, so typos such as `background_colour` are not silently ignored. Decision: emit a warning in the next minor release (an error under `--strict`, see 06-config-tooling/todo_3), and make it an error in the next major release, so configs that pass today do not break on upgrade. Apply the same rule to `icon` and `flavors` in the same change, and record it in CHANGELOG.md.
- [ ] Fix `yaml_section_parsers.dart`: `splashNode['background_color'] as String?` throws a cast error for non-string values. Throw `ConfigParseException` with the field path.
- [ ] Add tests for each rule at top level and flavor level.
- [ ] Sync docs: update README.md (section plus the `Configuration reference` tables), example/example.md, and add or update an example yml under example/. Confirm `test/integration/example_configs_test.dart` parses it. Add a CHANGELOG.md entry.
- [ ] Run `make verify`.

## Acceptance
- A typo or bad value under `splash` yields a clear, field-scoped error before generation starts.
- All splash errors are reported in one pass with other config errors.
- `make verify` passes.
