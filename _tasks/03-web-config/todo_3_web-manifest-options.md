# 3. [web] Add manifest options: theme_color, background_color, maskable
**Depends on:** 01-config-hardening/todo_2.

## Summary
`web/manifest.json` is updated for icons only. Add `web.theme_color`, `web.background_color` and `web.maskable` (maskable purpose for the padded icon) so PWAs install with the right colors.

## Files
- lib/src/config/models/platform_icon_config.dart
- lib/src/config/models/icon_config.dart
- lib/src/platforms/web/web_updater.dart
- lib/src/platforms/web/web_icon_generator.dart
- lib/src/config/yaml_icon_section_parser.dart
- lib/src/config/config_validator.dart
- test/platforms/web_updater_test.dart

## Steps
- [ ] Decide where the keys live: `icon.web.*` (recommended, since the block already exists) and record it.
- [ ] Update `theme_color` and `background_color` in `manifest.json`, and `<meta name="theme-color">` in `index.html`. Merge JSON without dropping unknown keys.
- [ ] Mark icons `purpose: maskable` only when padding is at least the safe-zone ratio, otherwise warn.
- [ ] Label these fields as web-only in the README reference table.
- [ ] Tests for a manifest with existing keys.
- [ ] Meets the "Definition of done for generator tasks" in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, fresh-project build check, semver and CHANGELOG note). Record the result of the fresh-project build check here.
- [ ] Sync docs: update README.md (section plus the `Configuration reference` tables), example/example.md, and add or update an example yml under example/. Confirm `test/integration/example_configs_test.dart` parses it. Add a CHANGELOG.md entry.
- [ ] Run `make verify`.

## Acceptance
- Manifest and HTML carry the configured colors.
- Other manifest keys survive a run.
- `make verify` passes.
