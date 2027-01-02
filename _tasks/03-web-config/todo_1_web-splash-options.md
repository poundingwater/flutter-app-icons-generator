# 1. [web] Add web-specific splash options
**Depends on:** 02-splash-cross-platform/todo_1.

## Summary
Web splash is the only one that works today, and its options do not fit mobile (CSS fit, fade timing, opt-out). Keep them under a separate `splash.web` key so the shared `splash` block stays platform-neutral.

## Files
- lib/src/config/models/splash_config.dart
- lib/src/config/yaml_section_parsers.dart
- lib/src/platforms/web/web_splash_generator.dart
- lib/src/config/config_validator.dart
- test/platforms/web_updater_test.dart
- test/platforms/web_html_idempotency_test.dart

## Steps
- [ ] Define `splash.web.enabled` (default true), `splash.web.image_fit` (`contain`, `cover`), `splash.web.fade_out_ms` (0–5000) and `splash.web.background_color` (falls back to `splash.background_color`).
- [ ] Emit the matching CSS and script into `web/index.html` between the existing markers so re-runs stay idempotent (`web_html_idempotency_test.dart`).
- [ ] Split `web_splash_generator.dart` (151 lines) before adding code so it stays under 200.
- [ ] Validate and test each option. Label the README section `Web-specific options`.
- [ ] Meets the "Definition of done for generator tasks" in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, fresh-project build check, semver and CHANGELOG note). Record the result of the fresh-project build check here.
- [ ] Sync docs: update README.md (section plus the `Configuration reference` tables), example/example.md, and add or update an example yml under example/. Confirm `test/integration/example_configs_test.dart` parses it. Add a CHANGELOG.md entry.
- [ ] Run `make verify`.

## Acceptance
- Web options live only under `splash.web`.
- Re-running the tool leaves `index.html` unchanged.
- `make verify` passes.
