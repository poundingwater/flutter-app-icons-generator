# 03.02 Native file fixtures

- [ ] Status: not started

## Goal
Real-world input files that tests and the pbxproj migration (phase 06) can rely on.

## Steps
1. Create `test/fixtures/` with, per sample project: `project.pbxproj` (iOS and macOS), `Info.plist`, `AndroidManifest.xml`, `build.gradle` and `build.gradle.kts`, `Runner.rc`, `my_application.cc`, `Podfile`.
2. Include: default single-target project, project with `RunnerTests`, project with an extension target, project already containing flavors.
3. Add a small `test/helpers/fixture_loader.dart`.
4. Replace inline string snippets in existing platform tests with fixtures where it reduces duplication. Do not rewrite passing tests wholesale.

## Acceptance criteria
- At least 4 pbxproj fixtures committed, generated from real `flutter create` output.
- Fixture provenance (Flutter version) noted in `test/fixtures/README.md`.
