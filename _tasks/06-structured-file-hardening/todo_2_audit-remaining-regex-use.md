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

- [ ] For each file, list every `RegExp` and the format it targets. Write the table at the bottom of this file.
- [ ] `Info.plist`: if any code edits it with regex, migrate to `package:xml`.
- [ ] `web_updater.dart`: JSON is already parsed with `jsonDecode`; if `index.html` is edited with regex, decide whether HTML needs a parser (`package:html`) or a documented exception with a test fixture.
- [ ] Ruby (`Podfile`), C++ (`my_application.cc`), `.rc`, Dart: not structured data formats in the sense of the policy. Record them as accepted text patches, each covered by the idempotency test.
- [ ] pbxproj regex is out of scope here (phase 07).
- [ ] Record the accepted exceptions in root `AGENTS.md` (finalized in `08-docs/todo_1`).

## Acceptance

- Every `RegExp` outside pbxproj code is either removed or listed as an accepted exception with a test.
