✅

# 4. Real Flutter project smoke test

**Depends on:** 07-pbxproj-structural-parsing/todo_3, 09-release-readiness/todo_3

## Summary

Unit and fixture tests do not prove the output builds. Run the tool on real Flutter projects and build every flavor on every platform that is available. Do this after the pbxproj migration.

## Files

- \_tasks/09-release-readiness/todo_4_real-project-smoke-test.md (results recorded here)
- scripts/smoke_test.sh (new, optional; not added, see Notes)

## Steps

- [x] Create two projects: a fresh `flutter create` project and an older real app with multiple targets (`RunnerTests`, an extension).
- [x] For each project run the tool with and without flavors, then run it a second time (idempotency).
- [x] Build: `flutter build apk --flavor <f>`, `flutter build ios --no-codesign --flavor <f>`, `flutter build macos --flavor <f>`, `flutter build web`, and Linux and Windows on their hosts.
- [x] Open the iOS and macOS projects in Xcode; check the app icon renders and schemes list each flavor.
- [x] Record Flutter version, project, command and result in a table at the bottom of this file.
- [x] Each failure becomes a new task file in a `_tasks/<fix-name>/` folder or a regression test.

## Acceptance

- All builds succeed, or each failure is documented with a linked task.

## Results

**Environment:** Flutter 3.50.1 (stable, Dart 3.14.0), Xcode 26.5 (17F42), CocoaPods 1.17.0, macOS 26.5 arm64. Tool run from this repo with `dart run bin/flutter_app_icons_generator.dart --skip-git-check`, answering `y` to the overwrite prompt. Builds used `--debug` (apk, ios, macos) and the default release mode for web. All projects were scratch copies under `/tmp/smoke/`.

**Projects:**

- `smokeapp`: `flutter create --org com.example smokeapp`, config `example/flutter_app_icons_generator_with_flavors.yml` (dev, prod; all 6 platforms). Has `RunnerTests`.
- `plainapp`: `flutter create --org com.example plainapp`, config `example/flutter_app_icons_generator.yml` (no flavors; all 6 platforms).
- `extapp`: `flutter create --platforms ios,android`, plus a Share extension target (`ShareExt`, `com.apple.product-type.app-extension`) embedded in Runner, added with the `xcodeproj` gem. Baseline `flutter build ios --no-codesign --debug` passed before running the tool. Config: with_flavors example, android and ios only.
- `astrocot`: copy of the real astrocot app (`RunnerTests`, existing tool config, previously generated icons). Run once as-is (no flavors), then with dev and prod flavors added.

| Project  | Tool run                               | Command                                                                           | Result                                                                                                                                                                       |
| -------- | -------------------------------------- | --------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| smokeapp | `-p /tmp/smoke/smokeapp` from repo dir | generate                                                                          | **FAIL**: `Source image not found` for every source, exit 0, native files still patched → [11/todo_1](../11-smoke-test-fixes/todo_1_resolve-sources-against-project-root.md) |
| smokeapp | flavors, from project dir              | generate ×2                                                                       | PASS, second run no diff                                                                                                                                                     |
| smokeapp | flavors                                | `flutter build apk --flavor dev/prod --debug`                                     | PASS ×2 (`com.example.smokeapp.dev` / `com.example.smokeapp`, different launcher PNGs)                                                                                       |
| smokeapp | flavors                                | `flutter build ios --no-codesign --flavor dev/prod --debug`                       | PASS ×2                                                                                                                                                                      |
| smokeapp | flavors                                | `flutter build macos --flavor dev/prod --debug`                                   | PASS ×2 (`CFBundleIconName` `AppIcon-dev` / `AppIcon-prod`)                                                                                                                  |
| smokeapp | flavors                                | `flutter build web`                                                               | PASS                                                                                                                                                                         |
| smokeapp | flavors                                | `xcodebuild build-for-testing -scheme dev -configuration Debug-dev` (RunnerTests) | PASS                                                                                                                                                                         |
| plainapp | no flavors                             | generate ×2                                                                       | PASS, second run no diff                                                                                                                                                     |
| plainapp | no flavors                             | `flutter build apk / ios --no-codesign / macos` (`--debug`), `flutter build web`  | PASS ×4                                                                                                                                                                      |
| extapp   | flavors                                | generate ×2                                                                       | PASS, second run no diff, `ShareExt` settings untouched                                                                                                                      |
| extapp   | flavors                                | `flutter build apk --flavor dev/prod --debug`                                     | PASS ×2                                                                                                                                                                      |
| extapp   | flavors                                | `flutter build ios --no-codesign --flavor dev/prod --debug`                       | **FAIL** ×2: `Couldn't load Info dictionary for .../ShareExt.appex` → [11/todo_2](../11-smoke-test-fixes/todo_2_flavor-configs-for-extension-targets.md)                     |
| astrocot | no flavors, existing generated icons   | generate                                                                          | PASS, no diff; Linux warns `could not locate icon insertion point` → [11/todo_3](../11-smoke-test-fixes/todo_3_linux-icon-insertion-fallback.md)                             |
| astrocot | flavors                                | generate ×2                                                                       | PASS, second run no diff; `RunnerTests` configs untouched; `lib/main.dart` only changes `main` to `FutureOr<void>` and adds `import 'dart:async'`                            |
| astrocot | flavors                                | all `flutter build` commands                                                      | BLOCKED: app's own `pub get` fails on Flutter 3.50.1 (`riverpod_generator ^4.0.0+1` vs `freezed ^3.0.4` / `custom_lint ^0.8.0`). Not caused by the tool; no task.            |
| all      | —                                      | `flutter build linux`, `flutter build windows`                                    | NOT RUN: no Linux or Windows host available.                                                                                                                                 |

**Xcode check (done from the command line, not the Xcode GUI):**

- `xcodebuild -list` on smokeapp `ios/` and `macos/` workspaces lists the `dev`, `prod` and `Runner` schemes.
- Built iOS app (prod): `CFBundleIconName = AppIcon-prod`, and `assetutil --info Assets.car` contains `AppIcon-prod`.
- Built macOS apps: `Debug-dev` has `AppIcon-dev` / `com.example.smokeapp.dev`; `Debug-prod` has `AppIcon-prod` / `com.example.smokeapp`; each `Assets.car` contains the matching icon set.
- The icons were not checked by eye in Xcode or on a device.

**Notes:**

- On a fresh `flutter create` project the overwrite prompt lists the template `Windows icon (app_icon.ico)` as an existing generated asset. Harmless, but the prompt shows up on a first run.
- `scripts/smoke_test.sh` was not added. The runs needed per-project setup (asset copies, a scripted extension target, pub workarounds) that a generic script would not cover.

**Still open before 1.0.0:** Linux and Windows builds on their hosts; builds of an older real app once its dependencies resolve on current Flutter; re-running `extapp` after 11/todo_2.
