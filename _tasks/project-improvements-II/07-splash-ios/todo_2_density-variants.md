# 2. iOS: @1x, @2x and @3x splash images
**Depends on:** 1.
## Summary
The same 1024 px file is written for all three scales. Generate real scales from the single source.
## Files
- lib/src/platforms/ios/splash/ios_splash_generator.dart (moved)
- lib/src/core/default_image_processor.dart
- test/platforms/ios/ios_splash_test.dart (from task 1)
## Steps
- [ ] Treat the source as the @3x asset. Write @2x at two thirds and @1x at one third, and update `Contents.json` with the three filenames. Record this rule.
- [ ] Clean the old single `splash.png` on re-run.
- [ ] Test sizes and aspect ratio.
- [ ] Meets the Definition of done for generator tasks in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, writes visible to `--dry-run`, warnings through `Logger.warning`, a case in the CI fresh-project job, CHANGELOG semver note).
- [ ] Sync docs and schema: README.md (section and `Configuration reference` tables), example/example.md, an example yml under example/ (confirm `test/integration/example_configs_test.dart` parses it), the `--init` template, `lib/src/config/known_keys.dart`, the JSON schema, and a CHANGELOG.md entry.
- [ ] Run `make verify`.
## Acceptance
- Three scaled files exist and `Contents.json` references them.
- `make verify` passes.
