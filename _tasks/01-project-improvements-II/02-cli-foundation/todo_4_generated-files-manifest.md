# 4. Make cleanup precise: generated-files manifest (decision first)
**Depends on:** 1.
## Summary
`DefaultAssetCleaner` deletes files by known names before regeneration. New splash outputs add more names and per-flavor folders. Check whether name-based deletion can remove a user file, and add a manifest of files the tool wrote only if it can.
## Files
- lib/src/core/asset_cleaner.dart
- lib/src/cli/platform_processor.dart
- lib/src/cli/dry_run/sandbox_differ.dart (from task 1)
- test/core/ (cleaner tests)
## Steps
- [ ] Read every deletion in `asset_cleaner.dart` and list each pattern that could match a user-owned file (for example a user's own `ic_launcher.png` or `splash.png`). Record the result here.
- [ ] Decide: if no pattern can hit a user file, close this task with that evidence and keep the naming convention `faig_` for new files (see `_tasks/AGENTS.md`). Otherwise continue.
- [ ] If needed: write the list of generated files per run (paths plus content hash) to a manifest file in the project, and make the cleaner delete only paths in the manifest whose hash still matches. Files changed by the user are left alone and listed in a warning.
- [ ] Tests: removing a config key removes its files, and a user-edited generated file survives with a warning.
- [ ] Run `make verify`.
## Acceptance
- The cleaner cannot delete a file the tool did not write, or the task is closed with evidence.
- `make verify` passes.
