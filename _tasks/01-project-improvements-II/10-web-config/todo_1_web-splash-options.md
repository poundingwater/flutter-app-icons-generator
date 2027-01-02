# 1. [web] Web-specific splash options
**Depends on:** 03-config-hardening/todo_5.
## Summary
Web splash is the only one that works today, and its options do not fit mobile (CSS fit, fade timing, opt-out). Keep them under a separate `splash.web` key so the shared `splash` block stays platform-neutral. Web is a single HTML file with markers the tool owns, so no own-file split is needed there.
## Files
- lib/src/config/models/splash/splash_web_config.dart (new)
- lib/src/config/yaml_splash_section_parser.dart (created or moved by an earlier task)
- lib/src/config/validation/splash_validator.dart (created or moved by an earlier task)
- lib/src/config/known_keys.dart (created or moved by an earlier task)
- lib/src/platforms/web/splash/web_splash_generator.dart (moved by 01-foundation/todo_2)
- lib/src/platforms/web/splash/web_splash_css_builder.dart (new)
- lib/src/platforms/web/splash/web_splash_html_injector.dart (new)
- test/platforms/web/web_updater_test.dart (created or moved by an earlier task)
- test/platforms/web/web_html_idempotency_test.dart (created or moved by an earlier task)
## Steps
- [ ] Split `web_splash_generator.dart` (151 lines) into generator, CSS builder and HTML injector before adding code, so each stays under 200 lines.
- [ ] Define `splash.web.enabled` (default true), `splash.web.image_fit` (`contain`, `cover`), `splash.web.fade_out_ms` (0–5000) and `splash.web.background_color` (falls back to `splash.background_color`).
- [ ] Emit the CSS and script into `web/index.html` between the existing markers so re-runs stay idempotent.
- [ ] Validate and test each option. Label the README section `Web-specific options`.
- [ ] Meets the Definition of done for generator tasks in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, writes visible to `--dry-run`, warnings through `Logger.warning`, a case in the CI fresh-project job, CHANGELOG semver note).
- [ ] Sync docs and schema: README.md (section and `Configuration reference` tables), example/example.md, an example yml under example/ (confirm `test/integration/example_configs_test.dart` parses it), the `--init` template, `lib/src/config/known_keys.dart`, the JSON schema, and a CHANGELOG.md entry.
- [ ] Run `make verify`.
## Acceptance
- Web options live only under `splash.web`.
- Re-running the tool leaves `index.html` unchanged.
- `make verify` passes.
