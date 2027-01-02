# 4. Validate the splash config and report unknown keys
**Depends on:** 3.
## Summary
`ConfigValidator` checks icon sources and padding only. Splash is checked in `ValidateSourcesStep` for file existence and in `YamlSectionParsers` for `image` being present. Add semantic checks so errors appear with the others, before any file is written. Also report unknown keys, so a typo such as `background_colour` is not silently ignored.
## Files
- lib/src/config/validation/splash_validator.dart (from task 1)
- lib/src/config/yaml_splash_section_parser.dart (from task 1)
- lib/src/config/known_keys.dart (new, single list of allowed keys)
- lib/src/config/source_path_guard.dart
- lib/src/cli/validate_sources_step.dart
- lib/src/shared/constants.dart
- test/config/config_validator_test.dart
- test/config/config_parser_test.dart
- test/core/image_limits_test.dart (limits reference)
## Steps
- [ ] Validate `splash.image` and `flavors.<name>.splash.image`: type is string, extension is png/jpg/jpeg, path stays inside the project (reuse `source_path_guard.dart`).
- [ ] Validate `background_color` with `ColorParser` (task 3) at top level and per flavor.
- [ ] Check image dimensions against the README minimum (1024×1024) and the 50 MiB / 8192 px maximum, reusing the icon limits.
- [ ] Put the allowed keys for `icon`, `icon.<platform>`, `splash`, `flavors.<name>` and `platforms` in `known_keys.dart`. Report unknown keys with the list of allowed ones. Decision: a warning in the next minor release (an error under `--strict`), an error in the next major release (tracked in `_tasks/02-next-major-release/todo_2_unknown-keys-become-errors.md`). Later tasks extend `known_keys.dart` and the JSON schema test (04-config-tooling/todo_2) checks it against the schema.
- [ ] Fix `yaml_splash_section_parser.dart`: a non-string `background_color` throws a cast error today. Throw `ConfigParseException` with the field path.
- [ ] Tests for each rule at top level and flavor level, including an unknown key under `icon`, `splash` and `flavors.<name>`.
- [ ] Sync docs: README.md (section and `Configuration reference` tables), example/example.md, an example yml under example/ (confirm `test/integration/example_configs_test.dart` parses it), CHANGELOG.md entry naming the semver impact.
- [ ] Run `make verify`.
## Acceptance
- A typo or bad value under `splash` yields a clear, field-scoped error before generation starts.
- Unknown keys under `icon`, `splash` and `flavors` produce a warning that names the allowed keys.
- All errors are reported in one pass.
- `make verify` passes.
