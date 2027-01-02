# 2. [web] Dark mode splash
**Depends on:** 02-splash-cross-platform/todo_3, 1.

## Summary
Use the shared dark fields from 02-splash-cross-platform task 3 and render them on web with a `prefers-color-scheme: dark` rule in `index.html`.

## Files
- lib/src/platforms/web/web_splash_generator.dart
- test/platforms/web_updater_test.dart
- test/platforms/web_html_idempotency_test.dart

## Steps
- [ ] Emit a `@media (prefers-color-scheme: dark)` block with the dark color, and a `<picture>`-style swap or CSS for `image_dark` written to `web/splash_dark.png`.
- [ ] Clean `splash_dark.png` when the dark image is removed from config.
- [ ] Idempotency test with and without dark values.
- [ ] Meets the "Definition of done for generator tasks" in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, fresh-project build check, semver and CHANGELOG note). Record the result of the fresh-project build check here.
- [ ] Sync docs: update README.md (section plus the `Configuration reference` tables), example/example.md, and add or update an example yml under example/. Confirm `test/integration/example_configs_test.dart` parses it. Add a CHANGELOG.md entry.
- [ ] Run `make verify`.

## Acceptance
- Dark values render only in dark mode.
- Removing dark config removes the generated HTML and file.
- `make verify` passes.
