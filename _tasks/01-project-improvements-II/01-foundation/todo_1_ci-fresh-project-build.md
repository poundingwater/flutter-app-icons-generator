# 1. Build a real Flutter project in CI, with and without flavors
**Depends on:** None.
## Summary
CI runs format, analyze and test against fixtures only. Nothing proves that a generated project still builds. Add a CI job that creates a project with `flutter create`, runs the tool, builds it, and runs the tool a second time to prove nothing changes. Run it first, on the current code, so later tasks have a baseline. Every later generator task adds its case here instead of a manual build check.
## Files
- .github/workflows/verify.yml (reference, unchanged)
- .github/workflows/fresh_project.yml (new)
- scripts/fresh_project_check.sh (new)
- scripts/test.mk (new target `e2e`)
- test/fixtures/e2e/plain.yml (new)
- test/fixtures/e2e/flavors.yml (new)
- CONTRIBUTING.md (how to add an e2e case)
- README.md (compatibility section)
## Steps
- [ ] Write `scripts/fresh_project_check.sh <plain|flavors>`: `flutter create` in a temp dir with all six platforms, `git init` and commit, copy the config and assets from `test/fixtures/e2e/` and `example/assets/`, run `dart run flutter_app_icons_generator` with the non-interactive flags in `lib/src/cli/arg_parser.dart`, then run it again and fail on any `git diff`.
- [ ] Build after generation. Ubuntu: `flutter build apk --debug` (with `--flavor <name>` for each flavor), `flutter build web`, `flutter build linux`. macOS: `flutter build ios --debug --no-codesign` (with `--flavor`), `flutter build macos --debug`. Windows: `flutter build windows`.
- [ ] Matrix: OS x `plain|flavors` x Flutter (current stable and previous stable, pinned with `subosito/flutter-action`). Run on pull requests to main and nightly. Set timeouts and cache the pub and Gradle directories.
- [ ] Run it on the current main before any other task and record here which combinations pass. File every failure as a task in the right folder.
- [ ] Add a `make e2e` target so the script also runs locally.
- [ ] README: state the Flutter and Dart versions that CI covers. CONTRIBUTING.md: explain how a generator task adds its case to `test/fixtures/e2e/`.
- [ ] Run `make verify`.
## Acceptance
- The job is green on main for `plain` and `flavors` on the Flutter versions listed in README.md.
- A second tool run on a real project changes no file.
- `make verify` passes.
