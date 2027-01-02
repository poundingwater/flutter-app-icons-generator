# 3. iOS 18 dark and tinted icon variants
**Depends on:** None.

## Summary
iOS 18 supports dark and tinted appearances in the `AppIcon` set. Add `icon.ios.dark` and `icon.ios.tinted` (image paths) and write the variants with `appearances` in `Contents.json`.

## Files
- lib/src/config/models/platform_icon_config.dart
- lib/src/config/yaml_icon_section_parser.dart
- lib/src/platforms/ios/ios_icon_generator.dart
- lib/src/platforms/macos/macos_contents_json.dart (reference)
- test/platforms/ios_updater_test.dart

## Steps
- [ ] Decide whether macOS gets the same fields. Record it.
- [ ] Write 1024 px images and the `Contents.json` entries with `appearances: [{appearance: luminosity, value: dark|tinted}]`. Check the current Xcode format against a real project before coding.
- [ ] Tests on a fixture asset catalog, including per-flavor `AppIcon-<flavor>.appiconset`.
- [ ] Meets the "Definition of done for generator tasks" in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, fresh-project build check, semver and CHANGELOG note). Record the result of the fresh-project build check here.
- [ ] Sync docs: update README.md (section plus the `Configuration reference` tables), example/example.md, and add or update an example yml under example/. Confirm `test/integration/example_configs_test.dart` parses it. Add a CHANGELOG.md entry.
- [ ] Run `make verify`.

## Acceptance
- Catalog contains dark and tinted entries only when configured.
- Xcode opens the set without warnings (manual check, record result).
- `make verify` passes.
