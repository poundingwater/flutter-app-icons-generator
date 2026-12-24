# 3. README, CHANGELOG and examples

**Depends on:** 05-git-safety-check/todo_1, 06-structured-file-hardening/todo_1

## Summary

Docs must match shipped behavior. The README labels splash screens "Work in Progress", which contradicts "production ready". Either finish the splash feature for every platform, or state precisely what is supported and what is not.

## Files

- README.md
- CHANGELOG.md
- CONTRIBUTING.md
- example/

## Steps

- [ ] Decide the splash scope with the user: ship as stable for the platforms it works on, or mark experimental in the config and README. Record the decision here.
- [ ] README: install (`dart pub global activate flutter_app_icons_generator` and `dev_dependencies`), a platform support matrix with per-platform limits, `--skip-git-check`, exit codes, troubleshooting, and a "what files get modified" section.
- [ ] README: add a "Safety" section: run on a clean git tree, review changes with `git diff` afterwards, and use `--skip-git-check` to silence the warning.
- [ ] Run every example config in `example/` through the tool against a fixture project in a test, so examples cannot rot.
- [ ] CONTRIBUTING: replace `dart test` with `make verify`; link to `AGENTS.md` conventions and `_tasks/`.
- [ ] CHANGELOG: one entry per user-visible change since 0.2.1, following Keep a Changelog.

## Acceptance

- All README commands run verbatim on a clean machine (checked by someone other than the author, or in CI).
- A test runs every file in `example/*.yml` through the parser and validator.
