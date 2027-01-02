# 2. [web] Dark mode splash
**Depends on:** 06-splash-android/todo_4, 1.
## Summary
Use the shared dark fields from 06-splash-android/todo_4 and render them on web with a `prefers-color-scheme: dark` rule in `index.html`.
## Files
- lib/src/platforms/web/splash/web_splash_css_builder.dart (from task 1)
- lib/src/platforms/web/splash/web_splash_generator.dart (moved)
- lib/src/core/asset_cleaner.dart
- test/platforms/web/web_updater_test.dart (created or moved by an earlier task)
- test/platforms/web/web_html_idempotency_test.dart (created or moved by an earlier task)
## Steps
- [ ] Emit a `@media (prefers-color-scheme: dark)` block with the dark color, and CSS (or a `<picture>` swap) for `image_dark` written to `web/splash_dark.png`.
- [ ] Clean `splash_dark.png` and the dark CSS when the dark image is removed from config.
- [ ] Idempotency test with and without dark values.
- [ ] Meets the Definition of done for generator tasks in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, writes visible to `--dry-run`, warnings through `Logger.warning`, a case in the CI fresh-project job, CHANGELOG semver note).
- [ ] Sync docs and schema: README.md (section and `Configuration reference` tables), example/example.md, an example yml under example/ (confirm `test/integration/example_configs_test.dart` parses it), the `--init` template, `lib/src/config/known_keys.dart`, the JSON schema, and a CHANGELOG.md entry.
- [ ] Run `make verify`.
## Acceptance
- Dark values render only in dark mode.
- Removing dark config removes the generated HTML and file.
- `make verify` passes.
