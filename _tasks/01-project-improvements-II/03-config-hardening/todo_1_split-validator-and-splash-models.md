# 1. Split the validator and splash models before adding to them
**Depends on:** 02-cli-foundation/todo_2.
## Summary
`config_validator.dart` is 133 lines and every later task adds rules to it. `splash_config.dart` gets about 15 new fields across the splash tasks. Restructure first, with no behavior change, so each later task adds a small file instead of growing one.
## Files
- lib/src/config/config_validator.dart
- lib/src/config/yaml_section_parsers.dart
- lib/src/config/config_model.dart
- lib/src/config/models/splash_config.dart
- lib/src/config/validation/icon_validator.dart (new)
- lib/src/config/validation/flavor_validator.dart (new)
- lib/src/config/validation/splash_validator.dart (new)
- lib/src/config/yaml_splash_section_parser.dart (new)
- lib/src/config/models/splash/ (new folder for splash sub-models)
- test/config/config_validator_test.dart
## Steps
- [ ] Split `ConfigValidator` into `validation/icon_validator.dart`, `flavor_validator.dart` and `splash_validator.dart`. `ConfigValidator` stays as the public entry point that collects all errors in one list.
- [ ] Move splash parsing out of `yaml_section_parsers.dart` into `yaml_splash_section_parser.dart`.
- [ ] Move `splash_config.dart` to `models/splash/splash_config.dart` and re-export it from `config_model.dart`. Later tasks add `splash_android12_config.dart`, `splash_branding_config.dart`, `splash_web_config.dart` and `splash_platform_override.dart` in that folder.
- [ ] Assert that validation messages are byte-identical before and after (snapshot the current messages in a test first).
- [ ] Run `make verify`.
## Acceptance
- No behavior or message change.
- No file in `lib/src/config/` is over 200 lines, with room for growth.
- `make verify` passes.
