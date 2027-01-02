# 4. iOS alpha removal option and App Store check
**Depends on:** None.

## Summary
The App Store rejects icons with an alpha channel. The property test `alpha_removal_test.dart` suggests removal exists. Check whether it is automatic, and expose `icon.ios.remove_alpha` (default true) with a flattening color.

## Files
- lib/src/platforms/ios/ios_icon_generator.dart
- lib/src/core/default_image_processor.dart
- lib/src/config/models/platform_icon_config.dart
- test/property/alpha_removal_test.dart

## Steps
- [ ] Read the current alpha handling and record it here. If it is already always on, this task only adds the option and the flatten color.
- [ ] Add `remove_alpha` and `alpha_background` (hex, default white). Validate with `ColorParser`.
- [ ] Extend `alpha_removal_test.dart`.
- [ ] Meets the "Definition of done for generator tasks" in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, fresh-project build check, semver and CHANGELOG note). Record the result of the fresh-project build check here.
- [ ] Sync docs: update README.md (section plus the `Configuration reference` tables), example/example.md, and add or update an example yml under example/. Confirm `test/integration/example_configs_test.dart` parses it. Add a CHANGELOG.md entry.
- [ ] Run `make verify`.

## Acceptance
- iOS icons have no alpha by default.
- The flatten color is configurable.
- `make verify` passes.
