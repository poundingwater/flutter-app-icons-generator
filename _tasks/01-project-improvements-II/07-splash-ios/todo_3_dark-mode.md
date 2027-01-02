# 3. iOS: dark mode splash
**Depends on:** 1, 2, 06-splash-android/todo_4.
## Summary
Write the dark appearance of the launch image and color, using the shared `image_dark` and `background_color_dark` fields added in 06-splash-android/todo_4.
## Files
- lib/src/platforms/ios/splash/ios_splash_generator.dart (moved)
- lib/src/platforms/ios/splash/ios_launch_colorset_writer.dart (from task 1)
- test/platforms/ios/ios_splash_test.dart (created or moved by an earlier task)
## Steps
- [ ] Add `appearances: [{appearance: luminosity, value: dark}]` entries to `FaigLaunchImage.imageset` and `FaigLaunchBackground.colorset` `Contents.json`. Check the current Xcode format against a real project before coding.
- [ ] Remove the dark entries and files when the config no longer has them.
- [ ] Meets the Definition of done for generator tasks in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, writes visible to `--dry-run`, warnings through `Logger.warning`, a case in the CI fresh-project job, CHANGELOG semver note).
- [ ] Sync docs and schema: README.md (section and `Configuration reference` tables), example/example.md, an example yml under example/ (confirm `test/integration/example_configs_test.dart` parses it), the `--init` template, `lib/src/config/known_keys.dart`, the JSON schema, and a CHANGELOG.md entry.
- [ ] Run `make verify`.
## Acceptance
- Dark entries exist only when configured.
- `make verify` passes.
