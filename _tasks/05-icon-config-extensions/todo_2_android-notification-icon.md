# 2. Android notification icon
**Depends on:** None.

## Summary
Notification icons must be white on transparent at specific sizes. Add `icon.android.notification` and write `drawable-<density>/ic_notification.png`.

## Files
- lib/src/config/models/platform_icon_config.dart
- lib/src/config/yaml_icon_section_parser.dart
- lib/src/platforms/android/android_icon_generator.dart
- lib/src/platforms/android/android_resource_writer.dart
- test/platforms/android_updater_test.dart

## Steps
- [ ] Sizes: 24, 36, 48, 72, 96 px for mdpi to xxxhdpi. Verify against the Android docs and record.
- [ ] Convert the source to white with alpha preserved. Warn when the source has no transparency.
- [ ] Write per flavor under `android/app/src/<flavor>/res/`.
- [ ] Meets the "Definition of done for generator tasks" in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, fresh-project build check, semver and CHANGELOG note). Record the result of the fresh-project build check here.
- [ ] Sync docs: update README.md (section plus the `Configuration reference` tables), example/example.md, and add or update an example yml under example/. Confirm `test/integration/example_configs_test.dart` parses it. Add a CHANGELOG.md entry.
- [ ] Run `make verify`.

## Acceptance
- Notification icons exist for all densities.
- A source without alpha produces a warning.
- `make verify` passes.
