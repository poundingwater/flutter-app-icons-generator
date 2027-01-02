# 2. Android notification icon
**Depends on:** 04-config-tooling/todo_2.
## Summary
Notification icons must be white on transparent at specific sizes. Add `icon.android.notification` and write `drawable-<density>/ic_notification.png`.
## Files
- lib/src/config/models/platform_icon_config.dart
- lib/src/config/yaml_icon_section_parser.dart
- lib/src/config/known_keys.dart (created or moved by an earlier task)
- lib/src/platforms/android/icon/android_icon_generator.dart (moved)
- lib/src/platforms/android/resources/android_resource_writer.dart (moved)
- test/platforms/android/android_updater_test.dart (created or moved by an earlier task)
## Steps
- [ ] Sizes: 24, 36, 48, 72, 96 px for mdpi to xxxhdpi. Verify against the Android docs and record.
- [ ] Convert the source to white with alpha preserved. Warn when the source has no transparency.
- [ ] Write per flavor under `android/app/src/<flavor>/res/`.
- [ ] Meets the Definition of done for generator tasks in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, writes visible to `--dry-run`, warnings through `Logger.warning`, a case in the CI fresh-project job, CHANGELOG semver note).
- [ ] Sync docs and schema: README.md (section and `Configuration reference` tables), example/example.md, an example yml under example/ (confirm `test/integration/example_configs_test.dart` parses it), the `--init` template, `lib/src/config/known_keys.dart`, the JSON schema, and a CHANGELOG.md entry.
- [ ] Run `make verify`.
## Acceptance
- Notification icons exist for all densities.
- A source without alpha produces a warning.
- `make verify` passes.
