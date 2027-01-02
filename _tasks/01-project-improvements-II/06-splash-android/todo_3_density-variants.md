# 3. Android: density-specific splash images
**Depends on:** 1.
## Summary
One 1024 px file is used for every screen density. Generate `mdpi` to `xxxhdpi` from the single source, using the density logic already used for icons.
## Files
- lib/src/platforms/android/splash/android_splash_generator.dart (moved)
- lib/src/platforms/android/resources/android_resource_writer.dart (moved)
- lib/src/core/default_image_processor.dart
- lib/src/core/asset_cleaner.dart
- test/property/android_density_test.dart
- test/platforms/android/android_splash_test.dart (from task 1)
## Steps
- [ ] Reuse the Android density table from the icon writer instead of adding a new one. Record where it lives.
- [ ] Treat the source as the xxxhdpi asset and write `drawable-<density>/faig_splash.png`. Remove the unsuffixed `drawable/faig_splash.png` from task 1 through `asset_cleaner.dart`.
- [ ] Property test: each output is no larger than the source and keeps the aspect ratio.
- [ ] Meets the Definition of done for generator tasks in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, writes visible to `--dry-run`, warnings through `Logger.warning`, a case in the CI fresh-project job, CHANGELOG semver note).
- [ ] Sync docs and schema: README.md (section and `Configuration reference` tables), example/example.md, an example yml under example/ (confirm `test/integration/example_configs_test.dart` parses it), the `--init` template, `lib/src/config/known_keys.dart`, the JSON schema, and a CHANGELOG.md entry.
- [ ] Run `make verify`.
## Acceptance
- All densities exist and the unsuffixed file is cleaned on re-run.
- `make verify` passes.
