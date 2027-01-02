# 2. Validate hex colors in one shared place
**Depends on:** None.

## Summary
A config can contain `background: "#11111"` (five digits) without a clear error. Found in `poundingwater-system/pws_flutter/flutter_app_icons_generator.yml` (`flavors.dev.icon.background`). Hex parsing is duplicated across the per-platform icon generators. Add one parser and validator for every color field.

## Files
- lib/src/shared/color_parser.dart (new)
- lib/src/config/config_validator.dart
- lib/src/config/models/background_config.dart
- lib/src/config/models/splash_config.dart
- lib/src/platforms/android/android_adaptive_icon_writer.dart
- lib/src/platforms/ios/ios_icon_generator.dart
- lib/src/platforms/macos/macos_icon_generator.dart
- lib/src/platforms/web/web_icon_generator.dart
- lib/src/platforms/linux/linux_icon_generator.dart
- test/config/config_validator_test.dart
- test/shared/color_parser_test.dart (new)

## Steps
- [ ] First reproduce: run the tool on a config with `background: "#11111"` and record the actual behavior (crash, silent wrong color, or error) here.
- [ ] Create `ColorParser` accepting `#RGB`, `#RRGGBB` and `#RRGGBBAA`. Decide whether `#RGB` and `#RRGGBBAA` stay supported and record it. Return a typed error with the field path.
- [ ] Call it from `ConfigValidator` for `icon.background`, `<platform>.background`, flavor variants and `splash.background_color` (and later splash color fields). Collect errors with the rest, do not fail first.
- [ ] Replace the duplicated hex parsing in the icon generators with `ColorParser`.
- [ ] Tests: valid forms, missing `#`, 5 and 7 digits, non-hex characters, and error message field paths.
- [ ] Sync docs: update README.md (section plus the `Configuration reference` tables), example/example.md, and add or update an example yml under example/. Confirm `test/integration/example_configs_test.dart` parses it. Add a CHANGELOG.md entry.
- [ ] Run `make verify`.

## Acceptance
- `"#11111"` fails validation with `flavors.dev.icon.background: invalid hex color` (or equivalent).
- No icon generator parses hex on its own.
- `make verify` passes.
