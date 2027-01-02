# 1. Android 13 themed (monochrome) icon
**Depends on:** None.

## Summary
Android 13 themed icons need a `<monochrome>` layer in the adaptive icon. Add `icon.android.monochrome` (image path) with a fallback to the foreground when omitted and `monochrome: true`.

## Files
- lib/src/config/models/platform_icon_config.dart
- lib/src/config/yaml_icon_section_parser.dart
- lib/src/platforms/android/android_adaptive_icon_writer.dart
- lib/src/platforms/android/android_icon_generator.dart
- test/platforms/android_updater_test.dart

## Steps
- [ ] Add the field and parse it. Validate that it is a path inside the project.
- [ ] Write `drawable-<density>/ic_launcher_monochrome.png` and add `<monochrome>` to `mipmap-anydpi-v26/ic_launcher.xml` through the XML DOM.
- [ ] Tests: with and without monochrome, and flavor variants.
- [ ] Meets the "Definition of done for generator tasks" in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, fresh-project build check, semver and CHANGELOG note). Record the result of the fresh-project build check here.
- [ ] Sync docs: update README.md (section plus the `Configuration reference` tables), example/example.md, and add or update an example yml under example/. Confirm `test/integration/example_configs_test.dart` parses it. Add a CHANGELOG.md entry.
- [ ] Run `make verify`.

## Acceptance
- Adaptive icon XML contains `<monochrome>` only when configured.
- Flavors write their own monochrome layer.
- `make verify` passes.
