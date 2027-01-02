# 3. [web] Manifest options: theme_color, background_color, maskable
**Depends on:** 03-config-hardening/todo_3, 01-foundation/todo_2.
## Summary
`web/manifest.json` is updated for icons only. Add `theme_color`, `background_color` and `maskable` so PWAs install with the right colors and icon shape.
## Files
- lib/src/config/models/platform_icon_config.dart
- lib/src/config/models/icon_config.dart
- lib/src/config/yaml_icon_section_parser.dart
- lib/src/config/validation/icon_validator.dart (created or moved by an earlier task)
- lib/src/config/known_keys.dart (created or moved by an earlier task)
- lib/src/platforms/web/web_updater.dart
- lib/src/platforms/web/icon/web_icon_generator.dart (moved)
- lib/src/platforms/web/manifest/web_manifest_updater.dart (new)
- test/platforms/web/web_updater_test.dart (created or moved by an earlier task)
## Steps
- [ ] Decide where the keys live: `icon.web.*` (recommended, since the block already exists) and record it.
- [ ] Update `theme_color` and `background_color` in `manifest.json`, and `<meta name="theme-color">` in `index.html`. Merge JSON without dropping unknown keys.
- [ ] Mark icons `purpose: maskable` only when padding is at least the safe-zone ratio, otherwise warn.
- [ ] Label these fields as web-only in the README reference table.
- [ ] Tests for a manifest with existing keys.
- [ ] Meets the Definition of done for generator tasks in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, writes visible to `--dry-run`, warnings through `Logger.warning`, a case in the CI fresh-project job, CHANGELOG semver note).
- [ ] Sync docs and schema: README.md (section and `Configuration reference` tables), example/example.md, an example yml under example/ (confirm `test/integration/example_configs_test.dart` parses it), the `--init` template, `lib/src/config/known_keys.dart`, the JSON schema, and a CHANGELOG.md entry.
- [ ] Run `make verify`.
## Acceptance
- Manifest and HTML carry the configured colors.
- Other manifest keys survive a run.
- `make verify` passes.
