# 5. Add splash sizing and placement options
**Depends on:** 1.

## Summary
The image is always centered at its native scale. Add `scale` and `gravity`, and a `branding` image at the bottom.

## Files
- lib/src/config/models/splash_config.dart
- lib/src/config/yaml_section_parsers.dart
- lib/src/config/config_validator.dart
- lib/src/platforms/android/android_splash_generator.dart
- lib/src/platforms/ios/ios_splash_generator.dart
- lib/src/core/default_image_processor.dart
- test/platforms/ios_updater_test.dart

## Steps
- [ ] Add `scale` (0.1–1.0, fraction of screen width) and `gravity` (`center`, `top`, `bottom`, `fill`, `cover`). Define defaults equal to today's behavior.
- [ ] Add `branding.image` and `branding.bottom_padding`. Apply in Android layer list and iOS storyboard constraints.
- [ ] Validate ranges and allowed values. Add tests for each.
- [ ] Meets the "Definition of done for generator tasks" in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, fresh-project build check, semver and CHANGELOG note). Record the result of the fresh-project build check here.
- [ ] Sync docs: update README.md (section plus the `Configuration reference` tables), example/example.md, and add or update an example yml under example/. Confirm `test/integration/example_configs_test.dart` parses it. Add a CHANGELOG.md entry.
- [ ] Run `make verify`.

## Acceptance
- Defaults produce identical output to the current version.
- Each new option changes the generated Android and iOS files as documented.
- `make verify` passes.
