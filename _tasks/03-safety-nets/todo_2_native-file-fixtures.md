# 2. Native file fixtures

**Depends on:** None.

## Summary

Real input files from `flutter create` for tests and for the pbxproj migration. Existing tests use inline snippets only.

## Files

- test/fixtures/ (new)
- test/fixtures/README.md (new)
- test/helpers/fixture_loader.dart (new)

## Steps

- [ ] Generate sample projects with `flutter create`; record the Flutter version in `test/fixtures/README.md`.
- [ ] Commit `project.pbxproj` for iOS and macOS in four variants: default, with `RunnerTests`, with an extension target, already flavored.
- [ ] Commit `Info.plist`, `AndroidManifest.xml`, `build.gradle`, `build.gradle.kts`, `Runner.rc`, `my_application.cc`, `Podfile`.
- [ ] Add `fixture_loader.dart` to copy a fixture set into a temp dir.
- [ ] Switch existing tests to fixtures only where it removes duplication.

## Acceptance

- At least 4 pbxproj fixtures committed.
- `make verify` passes.
