# 3. iOS 18 dark and tinted icon variants
**Depends on:** 05-ios-icon-compliance/todo_1.
## Summary
iOS 18 supports dark and tinted appearances in the `AppIcon` set. Add `icon.ios.dark` and `icon.ios.tinted` (image paths) and write the variants with `appearances` in `Contents.json`.
## Files
- lib/src/config/models/platform_icon_config.dart
- lib/src/config/yaml_icon_section_parser.dart
- lib/src/config/known_keys.dart (created or moved by an earlier task)
- lib/src/platforms/ios/icon/ios_icon_generator.dart (moved)
- lib/src/platforms/macos/icon/macos_contents_json.dart (moved, reference)
- test/platforms/ios/ios_updater_test.dart (created or moved by an earlier task)
## Steps
- [ ] Decide whether macOS gets the same fields. Record it.
- [ ] Write 1024 px images and the `Contents.json` entries with `appearances: [{appearance: luminosity, value: dark|tinted}]`. Check the current Xcode format against a real project before coding. Apply the alpha rule from 05-ios-icon-compliance/todo_1 to the new files.
- [ ] Tests on a fixture asset catalog, including per-flavor `AppIcon-<flavor>.appiconset`.
- [ ] Meets the Definition of done for generator tasks in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, writes visible to `--dry-run`, warnings through `Logger.warning`, a case in the CI fresh-project job, CHANGELOG semver note).
- [ ] Sync docs and schema: README.md (section and `Configuration reference` tables), example/example.md, an example yml under example/ (confirm `test/integration/example_configs_test.dart` parses it), the `--init` template, `lib/src/config/known_keys.dart`, the JSON schema, and a CHANGELOG.md entry.
- [ ] Run `make verify`.
## Acceptance
- Catalog contains dark and tinted entries only when configured.
- Xcode opens the set without warnings (manual check, record result).
- `make verify` passes.
