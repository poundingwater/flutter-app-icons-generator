# 2. Splash sizing, placement and branding
**Depends on:** 1.
## Summary
The image is always centered at its native scale. Add `scale` and `gravity`, and a `branding` image at the bottom. Android and iOS cannot express the same layout the same way, so the options are limited to what both can render.
## Files
- lib/src/config/models/splash/splash_config.dart (moved)
- lib/src/config/models/splash/splash_branding_config.dart (new)
- lib/src/config/yaml_splash_section_parser.dart (created or moved by an earlier task)
- lib/src/config/validation/splash_validator.dart (created or moved by an earlier task)
- lib/src/config/known_keys.dart (created or moved by an earlier task)
- lib/src/platforms/android/splash/android_launch_drawable_writer.dart (from 06-splash-android/todo_1)
- lib/src/platforms/ios/splash/ios_launch_storyboard_editor.dart (from 07-splash-ios/todo_1)
- test/platforms/android/android_splash_test.dart (created or moved by an earlier task)
- test/platforms/ios/ios_splash_test.dart (created or moved by an earlier task)
## Steps
- [ ] `scale` (0.1–1.0). iOS: proportional width constraint. Android: a layer-list item cannot size to a screen fraction, so convert to dp against a reference width of 360dp and set item `android:width` and `android:height`. That attribute needs API 23, so below that the image shows at native size. Record this limit in the README.
- [ ] `gravity`: `center`, `top`, `bottom`. The earlier `fill` and `cover` values are dropped because a layer-list bitmap stretches instead of covering. Defaults equal today's behavior.
- [ ] `branding.image` and `branding.bottom_padding`. Android below 12: second layer-list item. Android 12: `android_12.branding_image` (06-splash-android/todo_2). iOS: storyboard constraint.
- [ ] Validate ranges and allowed values, with a test for each.
- [ ] Meets the Definition of done for generator tasks in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, writes visible to `--dry-run`, warnings through `Logger.warning`, a case in the CI fresh-project job, CHANGELOG semver note).
- [ ] Sync docs and schema: README.md (section and `Configuration reference` tables), example/example.md, an example yml under example/ (confirm `test/integration/example_configs_test.dart` parses it), the `--init` template, `lib/src/config/known_keys.dart`, the JSON schema, and a CHANGELOG.md entry.
- [ ] Run `make verify`.
## Acceptance
- Defaults produce output identical to before this task.
- Each option changes the Android and iOS files as documented.
- `make verify` passes.
