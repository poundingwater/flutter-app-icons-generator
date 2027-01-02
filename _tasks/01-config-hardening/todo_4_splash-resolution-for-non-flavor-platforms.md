# 4. Define splash resolution for flavors and non-flavor platforms
**Depends on:** None.

## Summary
In `poundingwater-system/pws_flutter/flutter_app_icons_generator.yml` only `flavors.prod` has a `splash` block, and there is no top-level splash. It is undefined which splash web, linux, windows and macOS use, and what `dev` gets. Define the rule, implement it and document it.

## Files
- lib/src/config/config_resolver.dart
- lib/src/cli/generate_assets_step.dart
- lib/src/cli/splash_notice_step.dart
- lib/src/cli/validate_sources_step.dart
- lib/src/config/config_printer.dart
- test/cli/splash_notice_step_test.dart
- test/integration/pipeline_test.dart

## Steps
- [ ] Read how `generate_assets_step.dart` and `config_resolver.dart` choose the splash today and record the current behavior for the active config.
- [ ] Decide and record: (a) flavors inherit top-level `splash` when they have none, (b) non-flavor platforms use the top-level `splash` only, (c) warn when flavors exist but a non-flavor platform has no splash. Recommended: a, b and c.
- [ ] Implement the rule in `ConfigResolver` so the logic lives in one place, and make `SplashNoticeStep` list which flavors and platforms get no splash.
- [ ] Tests: flavor without splash, flavor with splash and no top-level splash, and top-level only.
- [ ] Meets the "Definition of done for generator tasks" in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, fresh-project build check, semver and CHANGELOG note). Record the result of the fresh-project build check here.
- [ ] Sync docs: update README.md (section plus the `Configuration reference` tables), example/example.md, and add or update an example yml under example/. Confirm `test/integration/example_configs_test.dart` parses it. Add a CHANGELOG.md entry.
- [ ] Run `make verify`.

## Acceptance
- The resolution rule is written in the README and covered by tests.
- The CLI prints which flavors or platforms get no splash.
- `make verify` passes.
