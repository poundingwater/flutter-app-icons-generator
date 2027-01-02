# 1. iOS: show the splash image and background color at launch
**Depends on:** 06-splash-android/todo_1.
## Summary
The tool writes `LaunchImage-<flavor>.imageset` files that no storyboard references. Make the launch screen show the image and color with own-prefixed assets (`FaigLaunchImage`, `FaigLaunchBackground`) and a minimal storyboard edit. The hard part is flavors: one `LaunchScreen.storyboard` is shared by every scheme.
## Files
- lib/src/platforms/ios/splash/ios_splash_generator.dart (moved by 01-foundation/todo_2)
- lib/src/platforms/ios/splash/ios_launch_storyboard_editor.dart (new)
- lib/src/platforms/ios/splash/ios_launch_colorset_writer.dart (new)
- lib/src/platforms/ios/flavor/ios_xcconfig_generator.dart (moved)
- lib/src/shared/xcode/ (structural pbxproj API, only if option B is chosen)
- lib/src/core/asset_cleaner.dart
- lib/src/cli/splash_notice_step.dart
- test/platforms/ios/ios_splash_test.dart (new)
- test/fixtures/base/ios
## Steps
- [ ] Inspect the launch storyboard of a fresh `flutter create` project (current stable Flutter). Record the Flutter version and the exact structure (image view name, background color, constraints).
- [ ] Write `Assets.xcassets/FaigLaunchImage.imageset` and `FaigLaunchBackground.colorset`. Never write into the user's `LaunchImage.imageset`.
- [ ] Decide wiring, and record it. Option A (recommended when all flavors share one splash): edit `LaunchScreen.storyboard` through `package:xml` (image name and background color reference only). Option B (only for flavors with different splashes): generate `FaigLaunchScreen-<flavor>.storyboard` files, add them to the Runner resources through the structural pbxproj API, and set `UILaunchStoryboardName` to `$(FAIG_LAUNCH_SCREEN)` in `Info.plist` with the value in each flavor xcconfig. Build B on a simulator before adopting it. If B is not reliable, flavors share one splash and the tool warns when flavor splashes differ.
- [ ] Skip a storyboard whose structure does not match a known template and list it in a warning.
- [ ] Stop writing `LaunchImage-<flavor>.imageset` (unreferenced) and clean it through `asset_cleaner.dart`. The old output is covered by the experimental label.
- [ ] Update `SplashNoticeStep`: iOS is wired.
- [ ] Fixture tests for the storyboard edit (template, customized, flavors) and idempotency.
- [ ] Add the iOS splash case to the CI fresh-project job, with and without flavors.
- [ ] Meets the Definition of done for generator tasks in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, writes visible to `--dry-run`, warnings through `Logger.warning`, a case in the CI fresh-project job, CHANGELOG semver note).
- [ ] Sync docs and schema: README.md (section and `Configuration reference` tables), example/example.md, an example yml under example/ (confirm `test/integration/example_configs_test.dart` parses it), the `--init` template, `lib/src/config/known_keys.dart`, the JSON schema, and a CHANGELOG.md entry.
- [ ] Run `make verify`.
## Acceptance
- A fresh project shows the image on the configured color at launch on a simulator, with and without flavors.
- Only the storyboard is edited in user-owned files (Option A), or only `Info.plist` and the project file (Option B).
- `make verify` passes.
