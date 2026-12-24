# 1. Native file fixtures

**Depends on:** 01-stabilize/todo_3

## Summary

Real input files from `flutter create` for tests and for the pbxproj migration. Existing tests use inline snippets only. Generating fixtures needs the Flutter SDK once, as a developer step; the package itself stays pure Dart.

## Files

- test/fixtures/ (new)
- test/fixtures/README.md (new)
- test/helpers/fixture_loader.dart (new)

## Steps

- [ ] Generate sample projects with `flutter create`; record the Flutter and Dart versions in `test/fixtures/README.md`.
- [ ] Commit `project.pbxproj` for iOS and macOS in four variants: default, with `RunnerTests`, with an extension target, already flavored.
- [ ] Commit `Info.plist`, `AndroidManifest.xml`, `build.gradle`, `build.gradle.kts`, `Runner.rc`, `my_application.cc`, `Podfile`, web `index.html` and `manifest.json`.
- [ ] Add `fixture_loader.dart` to copy a fixture set into a temp directory.
- [ ] Switch existing tests to fixtures only where it removes duplication.

## Acceptance

- At least 4 pbxproj fixtures are committed.
- `make verify` passes.
