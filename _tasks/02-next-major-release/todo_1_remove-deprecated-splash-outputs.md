# 1. Remove splash output for macOS, Linux and Windows
**Depends on:** 01-project-improvements-II/08-splash-unsupported-platforms/todo_1 (shipped in a minor release for at least one version).
## Summary
The deprecation warning shipped in a minor release. In the next major release, delete the generators and report "splash not supported" for these platforms.
## Files
- lib/src/platforms/macos/splash/macos_splash_generator.dart (created or moved by an earlier task)
- lib/src/platforms/linux/splash/linux_splash_generator.dart (created or moved by an earlier task)
- lib/src/platforms/windows/splash/windows_splash_generator.dart (created or moved by an earlier task)
- lib/src/core/asset_cleaner.dart
- lib/src/cli/splash_notice_step.dart
## Steps
- [ ] Delete the three generators and their wiring in the platform updaters.
- [ ] Make `asset_cleaner.dart` remove previously written `splash.png` and `LaunchImage` files when they carry generated content.
- [ ] `SplashNoticeStep` reports "splash not supported on this platform".
- [ ] Update README, examples, schema and the `--init` template. CHANGELOG.md entry marked breaking.
- [ ] Run `make verify`.
## Acceptance
- No splash file is written on macOS, Linux or Windows, and old ones are cleaned.
- `make verify` passes.
