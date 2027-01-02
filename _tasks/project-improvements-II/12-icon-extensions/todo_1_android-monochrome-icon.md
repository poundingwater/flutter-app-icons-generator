# 1. Android 13 themed (monochrome) icon
**Depends on:** 04-config-tooling/todo_2.
## Summary
Android 13 themed icons need a `<monochrome>` layer in the adaptive icon. Add `icon.android.monochrome` (image path) with a fallback to the foreground when omitted and `monochrome: true`.
## Files
- lib/src/config/models/platform_icon_config.dart
- lib/src/config/yaml_icon_section_parser.dart
- lib/src/config/known_keys.dart (created or moved by an earlier task)
- lib/src/platforms/android/icon/android_adaptive_icon_writer.dart (moved by 01-foundation/todo_2)
- lib/src/platforms/android/icon/android_icon_generator.dart (moved)
- test/platforms/android/android_updater_test.dart (created or moved by an earlier task)
## Steps
- [ ] Add the field and parse it. Validate that it is a path inside the project.
- [ ] Write `drawable-<density>/ic_launcher_monochrome.png` and add `<monochrome>` to `mipmap-anydpi-v26/ic_launcher.xml` through the XML DOM.
- [ ] Tests: with and without monochrome, and flavor variants.
- [ ] Meets the Definition of done for generator tasks in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, writes visible to `--dry-run`, warnings through `Logger.warning`, a case in the CI fresh-project job, CHANGELOG semver note).
- [ ] Sync docs and schema: README.md (section and `Configuration reference` tables), example/example.md, an example yml under example/ (confirm `test/integration/example_configs_test.dart` parses it), the `--init` template, `lib/src/config/known_keys.dart`, the JSON schema, and a CHANGELOG.md entry.
- [ ] Run `make verify`.
## Acceptance
- Adaptive icon XML contains `<monochrome>` only when configured.
- Flavors write their own monochrome layer.
- `make verify` passes.
