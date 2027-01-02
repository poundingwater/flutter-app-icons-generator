# 3. Validate hex colors in one shared place
**Depends on:** 1.
## Summary
A config can contain `background: "#11111"` (five digits) without a clear error. Found in `poundingwater-system/pws_flutter/flutter_app_icons_generator.yml` (`flavors.dev.icon.background`). Hex parsing is duplicated across the per-platform icon generators. Add one parser and validator for every color field.
## Files
- lib/src/shared/color_parser.dart (new)
- lib/src/config/validation/icon_validator.dart (from task 1)
- lib/src/config/validation/flavor_validator.dart (from task 1)
- lib/src/config/validation/splash_validator.dart (from task 1)
- lib/src/config/models/background_config.dart
- lib/src/platforms/android/android_adaptive_icon_writer.dart (moved by 01-foundation/todo_2)
- lib/src/platforms/ios/ios_icon_generator.dart (moved)
- lib/src/platforms/macos/macos_icon_generator.dart (moved)
- lib/src/platforms/web/web_icon_generator.dart (moved)
- lib/src/platforms/linux/linux_icon_generator.dart (moved)
- test/shared/color_parser_test.dart (new)
- test/config/config_validator_test.dart
## Steps
- [ ] First reproduce: run the tool on a config with `background: "#11111"` and record the actual behavior (crash, silent wrong color, or error) here.
- [ ] Create `ColorParser` accepting `#RGB`, `#RRGGBB` and `#RRGGBBAA`. Decide whether `#RGB` and `#RRGGBBAA` stay supported and record it. Return a typed error with the field path.
- [ ] Call it from the validators for `icon.background`, `<platform>.background`, flavor variants and `splash.background_color`. Collect errors with the rest, do not fail on the first.
- [ ] Replace the duplicated hex parsing in the icon generators with `ColorParser`.
- [ ] Tests: valid forms, missing `#`, 5 and 7 digits, non-hex characters, and error message field paths.
- [ ] Sync docs: README.md (section and `Configuration reference` tables), example/example.md, an example yml under example/ (confirm `test/integration/example_configs_test.dart` parses it), CHANGELOG.md entry.
- [ ] Run `make verify`.
## Acceptance
- `"#11111"` fails validation with `flavors.dev.icon.background: invalid hex color` (or equivalent).
- No icon generator parses hex on its own.
- `make verify` passes.
