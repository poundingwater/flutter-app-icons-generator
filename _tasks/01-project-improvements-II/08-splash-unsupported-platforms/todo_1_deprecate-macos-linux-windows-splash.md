# 1. Deprecate splash output on macOS, Linux and Windows
**Depends on:** 06-splash-android/todo_1, 07-splash-ios/todo_1.
## Summary
Flutter has no native splash on macOS, Linux or Windows. The tool still writes `splash.png` files there that nothing reads, which looks like support but is not. Step 1 (this task, minor release): keep the output, warn per platform, and report status per platform. Step 2 (next major release): remove, tracked in `_tasks/02-next-major-release/todo_1_remove-deprecated-splash-outputs.md`.
## Files
- lib/src/platforms/macos/splash/macos_splash_generator.dart (moved by 01-foundation/todo_2)
- lib/src/platforms/linux/splash/linux_splash_generator.dart (moved)
- lib/src/platforms/windows/splash/windows_splash_generator.dart (moved)
- lib/src/cli/splash_notice_step.dart
- README.md
- test/cli/splash_notice_step_test.dart
## Steps
- [ ] Verify on a fresh `flutter create` project (current stable Flutter) that macOS has no launch screen, and record the result. This replaces the earlier plan to write a color for macOS.
- [x] Decision: macOS, Linux and Windows are "not supported" for splash. Deprecate first, remove in the next major release.
- [ ] Print one `Logger.warning` per platform that has a configured splash: output is deprecated and unused. It counts under `--strict`.
- [ ] `SplashNoticeStep` prints per-platform status: wired (Android, iOS, web), file only and deprecated (macOS, Linux, Windows), with the manual step if any.
- [ ] README: platform table shows Splash as deprecated for these three, and the "Splash screen" section explains why.
- [ ] Remove the `experimental` label per platform only after the platform's fresh-project case passes in CI and a manual launch on an emulator or simulator is recorded here: Android ___, iOS ___, web ___.
- [ ] Update `test/cli/splash_notice_step_test.dart`.
- [ ] Add a CHANGELOG.md entry naming the deprecation and the planned removal version.
- [ ] Run `make verify`.
## Acceptance
- The CLI tells the user exactly which platforms show a splash and which do not.
- The removal is scheduled in a separate task.
- `make verify` passes.
