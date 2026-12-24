✅
# 1. Native file fixtures

**Depends on:** 01-stabilize/todo_3

## Summary

Real input files from `flutter create` for tests and for the pbxproj migration. Existing tests use inline snippets only. Generating fixtures needs the Flutter SDK once, as a developer step; the package itself stays pure Dart.

## Files

- test/fixtures/ (new)
- test/fixtures/README.md (new)
- test/helpers/fixture_loader.dart (new)

## Steps

- [x] Generate sample projects with `flutter create`; record the Flutter and Dart versions in `test/fixtures/README.md`.
- [x] Commit `project.pbxproj` for iOS and macOS in four variants: default, with `RunnerTests`, with an extension target, already flavored.
- [x] Commit `Info.plist`, `AndroidManifest.xml`, `build.gradle`, `build.gradle.kts`, `Runner.rc`, `my_application.cc`, `Podfile`, web `index.html` and `manifest.json`.
- [x] Add `fixture_loader.dart` to copy a fixture set into a temp directory.
- [x] Switch existing tests to fixtures only where it removes duplication.

## Acceptance

- At least 4 pbxproj fixtures are committed.
- `make verify` passes.

## Notes
- Flutter 3.50.1 / Dart 3.14.0 recorded in `test/fixtures/README.md`. Podfile and Groovy `build.gradle` are hand-written (not emitted by `flutter create`); the README says so.
- No existing test was switched to fixtures: their inline snippets are minimal and shared setup is not duplicated enough to justify it. New tests use `FixtureLoader`.
- Added `test/helpers/pbxproj_inspector.dart` (read-only config lookups for assertions).
