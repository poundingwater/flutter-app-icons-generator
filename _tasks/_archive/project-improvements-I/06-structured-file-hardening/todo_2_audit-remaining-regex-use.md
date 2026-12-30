✅
# 2. Audit remaining regex on structured files

**Depends on:** 06-structured-file-hardening/todo_1

## Summary

Root `AGENTS.md` bans regex on XML, plist and other structured formats. Besides the Android manifest and pbxproj, `RegExp` is used in files that handle JSON, HTML and plist-adjacent settings. Decide per file whether to migrate or to document an exception.

## Files

- lib/src/platforms/web/web_updater.dart
- lib/src/platforms/web/web_splash_generator.dart
- lib/src/platforms/ios/ios_updater.dart
- lib/src/platforms/macos/macos_updater.dart
- lib/src/platforms/linux/linux_updater.dart
- lib/src/platforms/windows/windows_updater.dart
- lib/src/shared/podfile/podfile_flavor_patcher.dart
- lib/src/shared/xcode/swift_version_resolver.dart
- lib/src/flavors/flavor_dart_generator.dart

## Steps

- [x] For each file, list every `RegExp` and the format it targets. Write the table at the bottom of this file.
- [x] `Info.plist`: if any code edits it with regex, migrate to `package:xml`.
- [x] `web_updater.dart`: JSON is already parsed with `jsonDecode`; if `index.html` is edited with regex, decide whether HTML needs a parser (`package:html`) or a documented exception with a test fixture.
- [x] Ruby (`Podfile`), C++ (`my_application.cc`), `.rc`, Dart: not structured data formats in the sense of the policy. Record them as accepted text patches, each covered by the idempotency test.
- [x] pbxproj regex is out of scope here (phase 07).
- [x] Record the accepted exceptions in root `AGENTS.md` (finalized in `08-docs/todo_1`).

## Acceptance

- Every `RegExp` outside pbxproj code is either removed or listed as an accepted exception with a test.

## Audit result

| File | RegExp target | Format | Decision | Test |
| --- | --- | --- | --- | --- |
| `web/web_updater.dart` | `<link rel="icon">`, `<head>` | HTML | Accepted exception | `web_updater_test.dart`, `web_html_idempotency_test.dart` |
| `web/web_splash_generator.dart` | injected `<style>`/`<div>`, `</head>`, `<body>` | HTML | Accepted exception. Fixed a bug: removal left stray indentation, so each run changed `index.html`. | `web_html_idempotency_test.dart` |
| `ios/ios_updater.dart` | `ASSETCATALOG_COMPILER_APPICON_NAME` | pbxproj | Out of scope (phase 07) | n/a |
| `macos/macos_updater.dart` | `ASSETCATALOG_COMPILER_APPICON_NAME`, `buildSettings = {` | pbxproj | Out of scope (phase 07) | n/a |
| `linux/linux_updater.dart` | `gtk_window_set_icon_from_file`, `gtk_window_set_default_size` | C++ | Accepted text patch | `linux_updater_test.dart` (second update unchanged) |
| `windows/windows_updater.dart` | `IDI_APP_ICON ICON "..."` | `.rc` | Accepted text patch | `windows_updater_test.dart` (replace, then second update unchanged) |
| `shared/podfile/podfile_flavor_patcher.dart` | `project 'Runner', {...}` block and mappings | Ruby | Accepted text patch | `podfile_flavor_patcher_test.dart` (idempotent) |
| `shared/xcode/swift_version_resolver.dart` | build configuration lists, `SWIFT_VERSION` | pbxproj | Out of scope (phase 07) | n/a |
| `flavors/flavor_dart_generator.dart` | none | Dart | Nothing to do | n/a |

- No code edits `Info.plist` with regex. No migration needed.
- HTML decision: no `package:html` dependency. Edits are narrow insert/replace operations on known tags, now covered by idempotency tests.
- Android gradle files, `flavor_main_dart_updater.dart`, `flavor_files_step.dart` and `macos_legacy_icon_cleaner.dart` (pbxproj) are outside the listed files. Gradle and Dart are text patches, covered by `idempotency_test.dart`.
