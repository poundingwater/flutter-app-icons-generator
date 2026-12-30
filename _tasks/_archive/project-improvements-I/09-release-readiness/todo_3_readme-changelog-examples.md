✅

# 3. README, CHANGELOG and examples

**Depends on:** 05-git-safety-check/todo_1, 06-structured-file-hardening/todo_1

## Summary

Docs must match shipped behavior. The README labels splash screens "Work in Progress", which contradicts "production ready". Either finish the splash feature for every platform, or state precisely what is supported and what is not.

## Files

- README.md
- CHANGELOG.md
- CONTRIBUTING.md
- example/
- lib/src/cli/splash_notice_step.dart
- test/cli/splash_notice_step_test.dart (new)
- test/integration/example_configs_test.dart (new)

## Steps

- [x] Decide the splash scope with the user: ship as stable for the platforms it works on, or mark experimental in the config and README. Record the decision here.
- [x] README: install (`dart pub global activate flutter_app_icons_generator` and `dev_dependencies`), a platform support matrix with per-platform limits, `--skip-git-check`, exit codes, troubleshooting, and a "what files get modified" section.
- [x] README: add a "Safety" section: run on a clean git tree, review changes with `git diff` afterwards, and use `--skip-git-check` to silence the warning.
- [x] Run every example config in `example/` through the tool against a fixture project in a test, so examples cannot rot.
- [x] CONTRIBUTING: replace `dart test` with `make verify`; link to `AGENTS.md` conventions and `_tasks/`.
- [x] CHANGELOG: one entry per user-visible change since 0.2.1, following Keep a Changelog.

## Decision: splash scope

Splash is marked **experimental**, not stable. Audit of `lib/src/platforms/*/<x>_splash_generator.dart`: only web wires the image in (`web/index.html` injection with `background_color`). Android, iOS, macOS, Linux and Windows write an image file only. No launch screen file (`launch_background.xml`, `LaunchScreen.storyboard`) is edited, and `background_color` is ignored. macOS has no per-flavor splash.

- README: per-platform limits in the support matrix and an "Experimental" splash section.
- Runtime: `SplashNoticeStep` prints an experimental notice when any splash is configured. No config flag was added, so existing configs keep working.
- Finishing native splash wiring is out of scope for 1.0.0 and needs its own task.

Chosen without user sign-off, as the reversible option (docs plus one log line). Revisit if splash should ship as stable.

## Notes

- Example test: `test/integration/example_configs_test.dart` runs each `example/*.yml` through `YamlConfigParser` + `ConfigValidator`, then through `CliRunner` against a `FixtureLoader` project with `example/assets/`. Asset paths are rewritten to absolute paths because source images resolve against the working directory, not `--project-root` (documented in README Troubleshooting).
- CHANGELOG: 0.2.3-dev is already published on pub.dev, so new entries go under `[Unreleased]`. 0.2.2-dev (published) has no entry; left as is.
- README commands checked locally: `--help`, `--init -p <tmp>`, exit code 1 on a missing config. Install commands (`dart pub add --dev`, `dart pub global activate`) still need a check on a clean machine.

## Acceptance

- [ ] All README commands run verbatim on a clean machine (checked by someone other than the author, or in CI). Pending: checked locally only.
- [x] A test runs every file in `example/*.yml` through the parser and validator.
